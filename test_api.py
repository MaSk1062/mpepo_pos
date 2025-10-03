#!/usr/bin/env python3
"""
Simple test script to verify the Mpepo POS API endpoints
Run this after starting the server to test basic functionality
"""

import requests
import json

BASE_URL = "http://localhost:5000/api"

def test_home():
    """Test the home endpoint"""
    print("Testing home endpoint...")
    try:
        response = requests.get("http://localhost:5000/")
        if response.status_code == 200:
            print("✓ Home endpoint working")
            print(f"  Response: {response.json()}")
        else:
            print(f"✗ Home endpoint failed: {response.status_code}")
    except Exception as e:
        print(f"✗ Home endpoint error: {e}")

def test_login():
    """Test user login"""
    print("\nTesting login endpoint...")
    try:
        login_data = {
            "username": "admin",
            "password": "admin123"
        }
        
        response = requests.post(f"{BASE_URL}/login", json=login_data)
        
        if response.status_code == 200:
            print("✓ Login successful")
            data = response.json()
            token = data.get('access_token')
            user = data.get('user')
            print(f"  User: {user.get('username')} ({user.get('role')})")
            return token
        else:
            print(f"✗ Login failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return None
    except Exception as e:
        print(f"✗ Login error: {e}")
        return None

def test_products(token):
    """Test products endpoint"""
    print("\nTesting products endpoint...")
    try:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
        response = requests.get(f"{BASE_URL}/products", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print(f"✓ Products endpoint working")
            print(f"  Found {data.get('count', 0)} products")
            
            # Show first few products
            products = data.get('products', [])
            for i, product in enumerate(products[:3]):
                print(f"  {i+1}. {product['name']} - KES {product['price']}")
        else:
            print(f"✗ Products endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
    except Exception as e:
        print(f"✗ Products error: {e}")

def test_categories(token):
    """Test categories endpoint"""
    print("\nTesting categories endpoint...")
    try:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
        response = requests.get(f"{BASE_URL}/categories", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print(f"✓ Categories endpoint working")
            print(f"  Found {data.get('count', 0)} categories")
            
            # Show categories
            categories = data.get('categories', [])
            for category in categories:
                print(f"  - {category['name']}: {category['description']}")
        else:
            print(f"✗ Categories endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
    except Exception as e:
        print(f"✗ Categories error: {e}")

def test_create_order(token):
    """Test order creation"""
    print("\nTesting order creation...")
    try:
        if not token:
            print("  Skipping (no auth token)")
            return
            
        order_data = {
            "items": [
                {
                    "product_id": 1,
                    "quantity": 2
                }
            ],
            "customer_name": "Test Customer",
            "customer_phone": "+254700000000",
            "payment_method": "cash"
        }
        
        headers = {"Authorization": f"Bearer {token}"}
        response = requests.post(f"{BASE_URL}/orders", json=order_data, headers=headers)
        
        if response.status_code == 201:
            data = response.json()
            print("✓ Order created successfully")
            order = data.get('order', {})
            print(f"  Order ID: {order.get('id')}")
            print(f"  Order Number: {order.get('order_number')}")
            print(f"  Total Amount: KES {order.get('total_amount')}")
            return order.get('id')
        else:
            print(f"✗ Order creation failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return None
    except Exception as e:
        print(f"✗ Order creation error: {e}")
        return None

def test_reports(token):
    """Test reports endpoint"""
    print("\nTesting reports endpoint...")
    try:
        if not token:
            print("  Skipping (no auth token)")
            return
            
        headers = {"Authorization": f"Bearer {token}"}
        response = requests.get(f"{BASE_URL}/reports/summary", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print("✓ Reports endpoint working")
            today = data.get('today', {})
            print(f"  Today's Orders: {today.get('orders', 0)}")
            print(f"  Today's Sales: KES {today.get('sales', 0)}")
        else:
            print(f"✗ Reports endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
    except Exception as e:
        print(f"✗ Reports error: {e}")

def main():
    """Run all tests"""
    print("=" * 50)
    print("Mpepo POS API Test Suite")
    print("=" * 50)
    
    # Test basic endpoints
    test_home()
    
    # Test authentication
    token = test_login()
    
    # Test protected endpoints
    test_products(token)
    test_categories(token)
    test_create_order(token)
    test_reports(token)
    
    print("\n" + "=" * 50)
    print("Test suite completed!")
    print("=" * 50)

if __name__ == "__main__":
    main()
