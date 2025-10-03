from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from models import Order, OrderItem, Product, User, db
from decimal import Decimal
from datetime import datetime
import uuid

orders_bp = Blueprint('orders', __name__)

def generate_order_number():
    """Generate a unique order number"""
    return f"ORD-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}"

def calculate_order_totals(items_data):
    """Calculate order subtotal, tax, and total"""
    subtotal = Decimal('0.00')
    
    for item_data in items_data:
        product_id = item_data.get('product_id')
        quantity = int(item_data.get('quantity', 1))
        
        product = Product.query.get(product_id)
        if not product or not product.is_available:
            raise ValueError(f"Product {product_id} not available")
        
        item_total = product.price * quantity
        subtotal += item_total
    
    # Calculate tax (assuming 16% VAT - adjust as needed)
    tax_rate = Decimal('0.16')
    tax_amount = subtotal * tax_rate
    total_amount = subtotal + tax_amount
    
    return subtotal, tax_amount, total_amount

@orders_bp.route('/orders', methods=['POST'])
@jwt_required()
def create_order():
    """Create a new order"""
    try:
        current_user_id = get_jwt_identity()
        
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        items_data = data.get('items', [])
        customer_name = data.get('customer_name', '')
        customer_phone = data.get('customer_phone', '')
        payment_method = data.get('payment_method', 'cash')
        
        if not items_data:
            return jsonify({'error': 'Order must contain at least one item'}), 400
        
        # Calculate totals
        try:
            subtotal, tax_amount, total_amount = calculate_order_totals(items_data)
        except ValueError as e:
            return jsonify({'error': str(e)}), 400
        
        # Create order
        order = Order(
            order_number=generate_order_number(),
            customer_name=customer_name,
            customer_phone=customer_phone,
            subtotal=subtotal,
            tax_amount=tax_amount,
            total_amount=total_amount,
            payment_method=payment_method,
            created_by=current_user_id
        )
        
        db.session.add(order)
        db.session.flush()  # Get the order ID
        
        # Create order items
        for item_data in items_data:
            product_id = item_data.get('product_id')
            quantity = int(item_data.get('quantity', 1))
            
            product = Product.query.get(product_id)
            unit_price = product.price
            item_total = unit_price * quantity
            
            order_item = OrderItem(
                order_id=order.id,
                product_id=product_id,
                quantity=quantity,
                unit_price=unit_price,
                total_price=item_total
            )
            
            db.session.add(order_item)
        
        db.session.commit()
        
        return jsonify({
            'message': 'Order created successfully',
            'order': order.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@orders_bp.route('/orders', methods=['GET'])
@jwt_required()
def get_orders():
    """Get all orders with optional filtering"""
    try:
        # Get query parameters
        status = request.args.get('status')
        payment_status = request.args.get('payment_status')
        date_from = request.args.get('date_from')
        date_to = request.args.get('date_to')
        
        # Build query
        query = Order.query
        
        if status:
            query = query.filter_by(status=status)
        
        if payment_status:
            query = query.filter_by(payment_status=payment_status)
        
        if date_from:
            try:
                date_from_obj = datetime.strptime(date_from, '%Y-%m-%d')
                query = query.filter(Order.created_at >= date_from_obj)
            except ValueError:
                pass
        
        if date_to:
            try:
                date_to_obj = datetime.strptime(date_to, '%Y-%m-%d')
                query = query.filter(Order.created_at <= date_to_obj)
            except ValueError:
                pass
        
        # Order by creation date (newest first)
        query = query.order_by(Order.created_at.desc())
        
        orders = query.all()
        
        return jsonify({
            'orders': [order.to_dict() for order in orders],
            'count': len(orders)
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@orders_bp.route('/orders/<int:order_id>', methods=['GET'])
@jwt_required()
def get_order(order_id):
    """Get a specific order by ID"""
    try:
        order = Order.query.get(order_id)
        
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        return jsonify({
            'order': order.to_dict()
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@orders_bp.route('/orders/<int:order_id>', methods=['PUT'])
@jwt_required()
def update_order(order_id):
    """Update order status and payment information"""
    try:
        order = Order.query.get(order_id)
        
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        # Update fields
        if 'status' in data:
            valid_statuses = ['pending', 'confirmed', 'completed', 'cancelled']
            if data['status'] in valid_statuses:
                order.status = data['status']
                if data['status'] == 'completed':
                    order.completed_at = datetime.utcnow()
            else:
                return jsonify({'error': 'Invalid status'}), 400
        
        if 'payment_status' in data:
            valid_payment_statuses = ['pending', 'paid', 'failed']
            if data['payment_status'] in valid_payment_statuses:
                order.payment_status = data['payment_status']
            else:
                return jsonify({'error': 'Invalid payment status'}), 400
        
        if 'payment_method' in data:
            valid_payment_methods = ['cash', 'card', 'mobile_money']
            if data['payment_method'] in valid_payment_methods:
                order.payment_method = data['payment_method']
            else:
                return jsonify({'error': 'Invalid payment method'}), 400
        
        db.session.commit()
        
        return jsonify({
            'message': 'Order updated successfully',
            'order': order.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@orders_bp.route('/orders/<int:order_id>/items', methods=['POST'])
@jwt_required()
def add_item_to_order(order_id):
    """Add an item to an existing order"""
    try:
        order = Order.query.get(order_id)
        
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        if order.status != 'pending':
            return jsonify({'error': 'Cannot modify order that is not pending'}), 400
        
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        product_id = data.get('product_id')
        quantity = int(data.get('quantity', 1))
        
        if not product_id:
            return jsonify({'error': 'Product ID is required'}), 400
        
        product = Product.query.get(product_id)
        if not product or not product.is_available:
            return jsonify({'error': 'Product not available'}), 400
        
        # Check if item already exists in order
        existing_item = OrderItem.query.filter_by(
            order_id=order_id, 
            product_id=product_id
        ).first()
        
        if existing_item:
            # Update quantity
            existing_item.quantity += quantity
            existing_item.total_price = existing_item.unit_price * existing_item.quantity
        else:
            # Create new item
            item_total = product.price * quantity
            new_item = OrderItem(
                order_id=order_id,
                product_id=product_id,
                quantity=quantity,
                unit_price=product.price,
                total_price=item_total
            )
            db.session.add(new_item)
        
        # Recalculate order totals
        subtotal, tax_amount, total_amount = calculate_order_totals([
            {'product_id': item.product_id, 'quantity': item.quantity}
            for item in order.items
        ])
        
        order.subtotal = subtotal
        order.tax_amount = tax_amount
        order.total_amount = total_amount
        
        db.session.commit()
        
        return jsonify({
            'message': 'Item added to order successfully',
            'order': order.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@orders_bp.route('/orders/<int:order_id>/items/<int:item_id>', methods=['DELETE'])
@jwt_required()
def remove_item_from_order(order_id, item_id):
    """Remove an item from an order"""
    try:
        order = Order.query.get(order_id)
        
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        if order.status != 'pending':
            return jsonify({'error': 'Cannot modify order that is not pending'}), 400
        
        item = OrderItem.query.filter_by(id=item_id, order_id=order_id).first()
        
        if not item:
            return jsonify({'error': 'Order item not found'}), 404
        
        db.session.delete(item)
        
        # Recalculate order totals
        remaining_items = OrderItem.query.filter_by(order_id=order_id).all()
        if remaining_items:
            subtotal, tax_amount, total_amount = calculate_order_totals([
                {'product_id': item.product_id, 'quantity': item.quantity}
                for item in remaining_items
            ])
        else:
            subtotal = tax_amount = total_amount = Decimal('0.00')
        
        order.subtotal = subtotal
        order.tax_amount = tax_amount
        order.total_amount = total_amount
        
        db.session.commit()
        
        return jsonify({
            'message': 'Item removed from order successfully',
            'order': order.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500
