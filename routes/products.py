from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from models import Product, Category, db
from decimal import Decimal

products_bp = Blueprint('products', __name__)

@products_bp.route('/products', methods=['GET'])
def get_products():
    """Get all available products"""
    try:
        # Get query parameters
        category_id = request.args.get('category_id', type=int)
        available_only = request.args.get('available_only', 'true').lower() == 'true'
        
        # Build query
        query = Product.query
        
        if category_id:
            query = query.filter_by(category_id=category_id)
        
        if available_only:
            query = query.filter_by(is_available=True)
        
        # Execute query
        products = query.all()
        
        return jsonify({
            'products': [product.to_dict() for product in products],
            'count': len(products)
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/products/<int:product_id>', methods=['GET'])
def get_product(product_id):
    """Get a specific product by ID"""
    try:
        product = Product.query.get(product_id)
        
        if not product:
            return jsonify({'error': 'Product not found'}), 404
        
        return jsonify({
            'product': product.to_dict()
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/products', methods=['POST'])
@jwt_required()
def create_product():
    """Create a new product (admin only)"""
    try:
        current_user_id = get_jwt_identity()
        # In a real app, you'd check if user is admin
        
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        name = data.get('name')
        price = data.get('price')
        category_id = data.get('category_id')
        description = data.get('description', '')
        stock_quantity = data.get('stock_quantity', 0)
        
        if not name or price is None or not category_id:
            return jsonify({'error': 'Name, price, and category_id are required'}), 400
        
        # Validate price
        try:
            price = Decimal(str(price))
            if price <= 0:
                return jsonify({'error': 'Price must be greater than 0'}), 400
        except:
            return jsonify({'error': 'Invalid price format'}), 400
        
        # Check if category exists
        category = Category.query.get(category_id)
        if not category:
            return jsonify({'error': 'Category not found'}), 404
        
        # Create new product
        new_product = Product(
            name=name,
            price=price,
            category_id=category_id,
            description=description,
            stock_quantity=stock_quantity
        )
        
        db.session.add(new_product)
        db.session.commit()
        
        return jsonify({
            'message': 'Product created successfully',
            'product': new_product.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/products/<int:product_id>', methods=['PUT'])
@jwt_required()
def update_product(product_id):
    """Update an existing product"""
    try:
        product = Product.query.get(product_id)
        
        if not product:
            return jsonify({'error': 'Product not found'}), 404
        
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        # Update fields
        if 'name' in data:
            product.name = data['name']
        
        if 'price' in data:
            try:
                price = Decimal(str(data['price']))
                if price <= 0:
                    return jsonify({'error': 'Price must be greater than 0'}), 400
                product.price = price
            except:
                return jsonify({'error': 'Invalid price format'}), 400
        
        if 'description' in data:
            product.description = data['description']
        
        if 'category_id' in data:
            category = Category.query.get(data['category_id'])
            if not category:
                return jsonify({'error': 'Category not found'}), 404
            product.category_id = data['category_id']
        
        if 'is_available' in data:
            product.is_available = bool(data['is_available'])
        
        if 'stock_quantity' in data:
            product.stock_quantity = int(data['stock_quantity'])
        
        db.session.commit()
        
        return jsonify({
            'message': 'Product updated successfully',
            'product': product.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/products/<int:product_id>', methods=['DELETE'])
@jwt_required()
def delete_product(product_id):
    """Delete a product (soft delete by setting is_available to False)"""
    try:
        product = Product.query.get(product_id)
        
        if not product:
            return jsonify({'error': 'Product not found'}), 404
        
        # Soft delete - set as unavailable instead of actually deleting
        product.is_available = False
        db.session.commit()
        
        return jsonify({
            'message': 'Product deleted successfully'
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/categories', methods=['GET'])
def get_categories():
    """Get all product categories"""
    try:
        categories = Category.query.filter_by(is_active=True).all()
        
        return jsonify({
            'categories': [category.to_dict() for category in categories],
            'count': len(categories)
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@products_bp.route('/categories', methods=['POST'])
@jwt_required()
def create_category():
    """Create a new product category"""
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        name = data.get('name')
        description = data.get('description', '')
        
        if not name:
            return jsonify({'error': 'Category name is required'}), 400
        
        # Check if category already exists
        if Category.query.filter_by(name=name).first():
            return jsonify({'error': 'Category with this name already exists'}), 409
        
        # Create new category
        new_category = Category(
            name=name,
            description=description
        )
        
        db.session.add(new_category)
        db.session.commit()
        
        return jsonify({
            'message': 'Category created successfully',
            'category': new_category.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500
