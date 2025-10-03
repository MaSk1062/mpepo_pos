#!/usr/bin/env python3
"""
Backend API Test Suite for Mpepo POS
Tests all major endpoints and functionality
"""

import requests
import json
import sys

BASE_URL = "http://localhost:5000/api"

def test_home():
    """Test the home endpoint"""
    print("Testing home endpoint...")
    try:
        response = requests.get("http://localhost:5000/")
        if response.status_code == 200:
            print("  PASS: Home endpoint working")
            print(f"  Response: {response.json()}")
            return True
        else:
            print(f"  FAIL: Home endpoint failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"  FAIL: Home endpoint error: {e}")
        return False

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
            print("  PASS: Login successful")
            data = response.json()
            token = data.get('access_token')
            user = data.get('user')
            print(f"  User: {user.get('username')} ({user.get('role')})")
            return token
        else:
            print(f"  FAIL: Login failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return None
    except Exception as e:
        print(f"  FAIL: Login error: {e}")
        return None

def test_products(token):
    """Test products endpoint"""
    print("\nTesting products endpoint...")
    try:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
        response = requests.get(f"{BASE_URL}/products", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print("  PASS: Products endpoint working")
            print(f"  Found {data.get('count', 0)} products")
            
            # Show first few products
            products = data.get('products', [])
            for i, product in enumerate(products[:3]):
                print(f"  {i+1}. {product['name']} - KES {product['price']}")
            return True
        else:
            print(f"  FAIL: Products endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return False
    except Exception as e:
        print(f"  FAIL: Products error: {e}")
        return False

def test_categories(token):
    """Test categories endpoint"""
    print("\nTesting categories endpoint...")
    try:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
        response = requests.get(f"{BASE_URL}/categories", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print("  PASS: Categories endpoint working")
            print(f"  Found {data.get('count', 0)} categories")
            
            # Show categories
            categories = data.get('categories', [])
            for category in categories:
                print(f"  - {category['name']}: {category['description']}")
            return True
        else:
            print(f"  FAIL: Categories endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return False
    except Exception as e:
        print(f"  FAIL: Categories error: {e}")
        return False

def test_create_order(token):
    """Test order creation"""
    print("\nTesting order creation...")
    try:
        if not token:
            print("  SKIP: No auth token")
            return False
            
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
            print("  PASS: Order created successfully")
            order = data.get('order', {})
            print(f"  Order ID: {order.get('id')}")
            print(f"  Order Number: {order.get('order_number')}")
            print(f"  Total Amount: KES {order.get('total_amount')}")
            return order.get('id')
        else:
            print(f"  FAIL: Order creation failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return None
    except Exception as e:
        print(f"  FAIL: Order creation error: {e}")
        return None

def test_reports(token):
    """Test reports endpoint"""
    print("\nTesting reports endpoint...")
    try:
        if not token:
            print("  SKIP: No auth token")
            return False
            
        headers = {"Authorization": f"Bearer {token}"}
        response = requests.get(f"{BASE_URL}/reports/summary", headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            print("  PASS: Reports endpoint working")
            today = data.get('today', {})
            print(f"  Today's Orders: {today.get('orders', 0)}")
            print(f"  Today's Sales: KES {today.get('sales', 0)}")
            return True
        else:
            print(f"  FAIL: Reports endpoint failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return False
    except Exception as e:
        print(f"  FAIL: Reports error: {e}")
        return False

def test_einvoice(token):
    """Test e-invoice generation"""
    print("\nTesting e-invoice generation...")
    try:
        if not token:
            print("  SKIP: No auth token")
            return False
            
        headers = {"Authorization": f"Bearer {token}"}
        
        # First create an order
        order_data = {
            "items": [{"product_id": 1, "quantity": 1}],
            "customer_name": "E-Invoice Test",
            "customer_phone": "+254700000001",
            "payment_method": "cash"
        }
        
        order_response = requests.post(f"{BASE_URL}/orders", json=order_data, headers=headers)
        if order_response.status_code != 201:
            print("  SKIP: Could not create test order")
            return False
            
        order_id = order_response.json().get('order', {}).get('id')
        
        # Complete the order first (required for e-invoice)
        complete_data = {"status": "completed"}
        complete_response = requests.put(f"{BASE_URL}/orders/{order_id}", json=complete_data, headers=headers)
        if complete_response.status_code != 200:
            print("  SKIP: Could not complete test order")
            return False
        
        # Generate e-invoice
        response = requests.post(f"{BASE_URL}/einvoice/generate/{order_id}", headers=headers)
        
        if response.status_code == 201:
            data = response.json()
            print("  PASS: E-invoice generated successfully")
            einvoice = data.get('einvoice', {})
            print(f"  Invoice ID: {einvoice.get('id')}")
            print(f"  Invoice Number: {einvoice.get('invoice_number')}")
            return True
        elif response.status_code == 503:
            # E-invoice created but Tax Authority API not available (expected in test)
            data = response.json()
            einvoice = data.get('einvoice', {})
            print("  PASS: E-invoice generated (Tax Authority API unavailable - expected)")
            print(f"  Invoice ID: {einvoice.get('id')}")
            print(f"  Invoice Number: {einvoice.get('invoice_number')}")
            print(f"  Status: {einvoice.get('submission_status')}")
            return True
        else:
            print(f"  FAIL: E-invoice generation failed: {response.status_code}")
            print(f"  Response: {response.text}")
            return False
    except Exception as e:
        print(f"  FAIL: E-invoice error: {e}")
        return False

def main():
    """Run all tests"""
    print("=" * 60)
    print("Mpepo POS Backend API Test Suite")
    print("=" * 60)
    
    test_results = []
    
    # Test basic endpoints
    test_results.append(("Home Endpoint", test_home()))
    
    # Test authentication
    token = test_login()
    test_results.append(("Login", token is not None))
    
    if token:
        # Test protected endpoints
        test_results.append(("Products", test_products(token)))
        test_results.append(("Categories", test_categories(token)))
        test_results.append(("Order Creation", test_create_order(token) is not None))
        test_results.append(("Reports", test_reports(token)))
        test_results.append(("E-Invoice", test_einvoice(token)))
    
    # Summary
    print("\n" + "=" * 60)
    print("TEST SUMMARY")
    print("=" * 60)
    
    passed = 0
    total = len(test_results)
    
    for test_name, result in test_results:
        status = "PASS" if result else "FAIL"
        print(f"{test_name:20} : {status}")
        if result:
            passed += 1
    
    print(f"\nResults: {passed}/{total} tests passed")
    
    if passed == total:
        print("SUCCESS: All tests passed! Backend is working correctly.")
        return 0
    else:
        print("FAILURE: Some tests failed. Check the output above for details.")
        return 1

if __name__ == "__main__":
    sys.exit(main())
