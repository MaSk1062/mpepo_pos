from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from models import Order, OrderItem, Product, Category, db
from sqlalchemy import func, and_
from datetime import datetime, timedelta
from decimal import Decimal

reports_bp = Blueprint('reports', __name__)

@reports_bp.route('/reports/daily', methods=['GET'])
@jwt_required()
def get_daily_report():
    """Get daily sales report"""
    try:
        # Get query parameters
        date_str = request.args.get('date')
        if date_str:
            try:
                report_date = datetime.strptime(date_str, '%Y-%m-%d').date()
            except ValueError:
                return jsonify({'error': 'Invalid date format. Use YYYY-MM-DD'}), 400
        else:
            report_date = datetime.now().date()
        
        # Get start and end of the day
        start_datetime = datetime.combine(report_date, datetime.min.time())
        end_datetime = datetime.combine(report_date, datetime.max.time())
        
        # Query orders for the specific day
        daily_orders = Order.query.filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).all()
        
        # Calculate daily totals
        total_orders = len(daily_orders)
        total_sales = sum(order.total_amount for order in daily_orders)
        total_tax = sum(order.tax_amount for order in daily_orders)
        completed_orders = len([o for o in daily_orders if o.status == 'completed'])
        pending_orders = len([o for o in daily_orders if o.status == 'pending'])
        cancelled_orders = len([o for o in daily_orders if o.status == 'cancelled'])
        
        # Payment method breakdown
        payment_methods = {}
        for order in daily_orders:
            method = order.payment_method
            if method not in payment_methods:
                payment_methods[method] = {'count': 0, 'amount': Decimal('0.00')}
            payment_methods[method]['count'] += 1
            payment_methods[method]['amount'] += order.total_amount
        
        # Convert Decimal to float for JSON serialization
        for method in payment_methods:
            payment_methods[method]['amount'] = float(payment_methods[method]['amount'])
        
        # Top selling products for the day
        daily_items = db.session.query(
            OrderItem.product_id,
            Product.name,
            func.sum(OrderItem.quantity).label('total_quantity'),
            func.sum(OrderItem.total_price).label('total_revenue')
        ).join(Product).join(Order).filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).group_by(OrderItem.product_id, Product.name).order_by(
            func.sum(OrderItem.total_price).desc()
        ).limit(10).all()
        
        top_products = []
        for item in daily_items:
            top_products.append({
                'product_id': item.product_id,
                'product_name': item.name,
                'total_quantity': int(item.total_quantity),
                'total_revenue': float(item.total_revenue)
            })
        
        return jsonify({
            'date': report_date.strftime('%Y-%m-%d'),
            'summary': {
                'total_orders': total_orders,
                'total_sales': float(total_sales),
                'total_tax': float(total_tax),
                'completed_orders': completed_orders,
                'pending_orders': pending_orders,
                'cancelled_orders': cancelled_orders
            },
            'payment_methods': payment_methods,
            'top_products': top_products,
            'orders': [order.to_dict() for order in daily_orders]
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@reports_bp.route('/reports/weekly', methods=['GET'])
@jwt_required()
def get_weekly_report():
    """Get weekly sales report"""
    try:
        # Get query parameters
        week_start_str = request.args.get('week_start')
        if week_start_str:
            try:
                week_start = datetime.strptime(week_start_str, '%Y-%m-%d').date()
            except ValueError:
                return jsonify({'error': 'Invalid date format. Use YYYY-MM-DD'}), 400
        else:
            # Default to current week (Monday as start)
            today = datetime.now().date()
            days_since_monday = today.weekday()
            week_start = today - timedelta(days=days_since_monday)
        
        week_end = week_start + timedelta(days=6)
        
        # Get start and end of the week
        start_datetime = datetime.combine(week_start, datetime.min.time())
        end_datetime = datetime.combine(week_end, datetime.max.time())
        
        # Query orders for the week
        weekly_orders = Order.query.filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).all()
        
        # Calculate weekly totals
        total_orders = len(weekly_orders)
        total_sales = sum(order.total_amount for order in weekly_orders)
        total_tax = sum(order.tax_amount for order in weekly_orders)
        completed_orders = len([o for o in weekly_orders if o.status == 'completed'])
        pending_orders = len([o for o in weekly_orders if o.status == 'pending'])
        cancelled_orders = len([o for o in weekly_orders if o.status == 'cancelled'])
        
        # Daily breakdown
        daily_breakdown = {}
        current_date = week_start
        while current_date <= week_end:
            daily_breakdown[current_date.strftime('%Y-%m-%d')] = {
                'orders': 0,
                'sales': 0.0,
                'completed': 0
            }
            current_date += timedelta(days=1)
        
        for order in weekly_orders:
            order_date = order.created_at.date().strftime('%Y-%m-%d')
            if order_date in daily_breakdown:
                daily_breakdown[order_date]['orders'] += 1
                daily_breakdown[order_date]['sales'] += float(order.total_amount)
                if order.status == 'completed':
                    daily_breakdown[order_date]['completed'] += 1
        
        # Top selling products for the week
        weekly_items = db.session.query(
            OrderItem.product_id,
            Product.name,
            func.sum(OrderItem.quantity).label('total_quantity'),
            func.sum(OrderItem.total_price).label('total_revenue')
        ).join(Product).join(Order).filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).group_by(OrderItem.product_id, Product.name).order_by(
            func.sum(OrderItem.total_price).desc()
        ).limit(15).all()
        
        top_products = []
        for item in weekly_items:
            top_products.append({
                'product_id': item.product_id,
                'product_name': item.name,
                'total_quantity': int(item.total_quantity),
                'total_revenue': float(item.total_revenue)
            })
        
        # Category breakdown
        category_sales = db.session.query(
            Category.name,
            func.sum(OrderItem.total_price).label('total_revenue'),
            func.sum(OrderItem.quantity).label('total_quantity')
        ).join(Product).join(OrderItem).join(Order).filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).group_by(Category.name).order_by(
            func.sum(OrderItem.total_price).desc()
        ).all()
        
        category_breakdown = []
        for cat in category_sales:
            category_breakdown.append({
                'category_name': cat.name,
                'total_revenue': float(cat.total_revenue),
                'total_quantity': int(cat.total_quantity)
            })
        
        return jsonify({
            'week_start': week_start.strftime('%Y-%m-%d'),
            'week_end': week_end.strftime('%Y-%m-%d'),
            'summary': {
                'total_orders': total_orders,
                'total_sales': float(total_sales),
                'total_tax': float(total_tax),
                'completed_orders': completed_orders,
                'pending_orders': pending_orders,
                'cancelled_orders': cancelled_orders,
                'average_daily_sales': float(total_sales / 7) if total_orders > 0 else 0.0
            },
            'daily_breakdown': daily_breakdown,
            'top_products': top_products,
            'category_breakdown': category_breakdown
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@reports_bp.route('/reports/summary', methods=['GET'])
@jwt_required()
def get_summary_report():
    """Get a quick summary of today's sales"""
    try:
        today = datetime.now().date()
        start_datetime = datetime.combine(today, datetime.min.time())
        end_datetime = datetime.combine(today, datetime.max.time())
        
        # Today's orders
        today_orders = Order.query.filter(
            and_(
                Order.created_at >= start_datetime,
                Order.created_at <= end_datetime
            )
        ).all()
        
        # Quick stats
        total_orders = len(today_orders)
        total_sales = sum(order.total_amount for order in today_orders)
        completed_orders = len([o for o in today_orders if o.status == 'completed'])
        
        # Yesterday comparison
        yesterday = today - timedelta(days=1)
        yesterday_start = datetime.combine(yesterday, datetime.min.time())
        yesterday_end = datetime.combine(yesterday, datetime.max.time())
        
        yesterday_orders = Order.query.filter(
            and_(
                Order.created_at >= yesterday_start,
                Order.created_at <= yesterday_end
            )
        ).all()
        
        yesterday_sales = sum(order.total_amount for order in yesterday_orders)
        
        # Calculate percentage change
        if yesterday_sales > 0:
            sales_change_percent = ((total_sales - yesterday_sales) / yesterday_sales) * 100
        else:
            sales_change_percent = 0
        
        return jsonify({
            'date': today.strftime('%Y-%m-%d'),
            'today': {
                'orders': total_orders,
                'sales': float(total_sales),
                'completed': completed_orders
            },
            'yesterday': {
                'sales': float(yesterday_sales)
            },
            'change': {
                'sales_percent': round(sales_change_percent, 2)
            }
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500
