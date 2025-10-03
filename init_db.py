#!/usr/bin/env python3
"""
Database initialization script for Mpepo Kitchen Smart POS
This script creates the database tables and populates them with sample data.
"""

from app import app, db
from models import User, Category, Product
from werkzeug.security import generate_password_hash
from datetime import datetime

def init_database():
    """Initialize the database with tables and sample data"""
    with app.app_context():
        # Create all tables
        print("Creating database tables...")
        db.create_all()
        
        # Check if admin user already exists
        admin_user = User.query.filter_by(username='admin').first()
        if not admin_user:
            print("Creating admin user...")
            admin_user = User(
                username='admin',
                email='admin@mpepo.com',
                role='admin',
                is_active=True
            )
            admin_user.set_password('admin123')
            db.session.add(admin_user)
        
        # Check if sample categories exist
        if Category.query.count() == 0:
            print("Creating sample categories...")
            categories = [
                Category(name='Main Dishes', description='Primary meal items'),
                Category(name='Side Dishes', description='Accompanying food items'),
                Category(name='Beverages', description='Drinks and refreshments'),
                Category(name='Desserts', description='Sweet treats and desserts'),
                Category(name='Appetizers', description='Starters and snacks')
            ]
            
            for category in categories:
                db.session.add(category)
        
        # Check if sample products exist
        if Product.query.count() == 0:
            print("Creating sample products...")
            
            # Get category IDs
            main_dishes = Category.query.filter_by(name='Main Dishes').first()
            side_dishes = Category.query.filter_by(name='Side Dishes').first()
            beverages = Category.query.filter_by(name='Beverages').first()
            desserts = Category.query.filter_by(name='Desserts').first()
            appetizers = Category.query.filter_by(name='Appetizers').first()
            
            products = [
                # Main Dishes
                Product(
                    name='Chicken Biryani',
                    description='Fragrant rice dish with tender chicken and aromatic spices',
                    price=1200.00,
                    category_id=main_dishes.id,
                    stock_quantity=50
                ),
                Product(
                    name='Beef Steak',
                    description='Grilled beef steak with herbs and spices',
                    price=2500.00,
                    category_id=main_dishes.id,
                    stock_quantity=30
                ),
                Product(
                    name='Fish Curry',
                    description='Fresh fish cooked in rich coconut curry sauce',
                    price=1800.00,
                    category_id=main_dishes.id,
                    stock_quantity=25
                ),
                
                # Side Dishes
                Product(
                    name='Pilau Rice',
                    description='Aromatic rice cooked with spices and vegetables',
                    price=400.00,
                    category_id=side_dishes.id,
                    stock_quantity=100
                ),
                Product(
                    name='Chapati',
                    description='Soft flatbread made from whole wheat flour',
                    price=50.00,
                    category_id=side_dishes.id,
                    stock_quantity=200
                ),
                Product(
                    name='Mixed Vegetables',
                    description='Fresh seasonal vegetables stir-fried with herbs',
                    price=300.00,
                    category_id=side_dishes.id,
                    stock_quantity=80
                ),
                
                # Beverages
                Product(
                    name='Fresh Juice',
                    description='Freshly squeezed fruit juice (orange, mango, or passion)',
                    price=200.00,
                    category_id=beverages.id,
                    stock_quantity=100
                ),
                Product(
                    name='Masala Chai',
                    description='Traditional spiced tea with milk',
                    price=100.00,
                    category_id=beverages.id,
                    stock_quantity=150
                ),
                Product(
                    name='Soda',
                    description='Carbonated soft drinks (Coke, Sprite, Fanta)',
                    price=150.00,
                    category_id=beverages.id,
                    stock_quantity=200
                ),
                
                # Desserts
                Product(
                    name='Gulab Jamun',
                    description='Sweet milk dumplings in sugar syrup',
                    price=150.00,
                    category_id=desserts.id,
                    stock_quantity=60
                ),
                Product(
                    name='Ice Cream',
                    description='Vanilla, chocolate, or strawberry ice cream',
                    price=200.00,
                    category_id=desserts.id,
                    stock_quantity=80
                ),
                
                # Appetizers
                Product(
                    name='Samosa',
                    description='Crispy pastry filled with spiced potatoes and peas',
                    price=100.00,
                    category_id=appetizers.id,
                    stock_quantity=120
                ),
                Product(
                    name='Chicken Wings',
                    description='Crispy fried chicken wings with dipping sauce',
                    price=800.00,
                    category_id=appetizers.id,
                    stock_quantity=40
                )
            ]
            
            for product in products:
                db.session.add(product)
        
        # Commit all changes
        try:
            db.session.commit()
            print("Database initialized successfully!")
            print("\nDefault credentials:")
            print("Username: admin")
            print("Password: admin123")
            print("\nSample data has been created:")
            print(f"- {Category.query.count()} categories")
            print(f"- {Product.query.count()} products")
            print(f"- {User.query.count()} users")
            
        except Exception as e:
            db.session.rollback()
            print(f"Error initializing database: {e}")

if __name__ == '__main__':
    init_database()
