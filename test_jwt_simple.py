#!/usr/bin/env python3
"""
Simple JWT test to isolate the issue
"""

import requests
import json

BASE_URL = "http://localhost:5000/api"

def test_simple():
    """Test simple JWT flow"""
    print("=== Simple JWT Test ===")
    
    # 1. Login
    print("1. Login...")
    login_data = {"username": "admin", "password": "admin123"}
    response = requests.post(f"{BASE_URL}/login", json=login_data)
    
    if response.status_code != 200:
        print(f"Login failed: {response.text}")
        return
    
    token = response.json()['access_token']
    print(f"Token: {token[:50]}...")
    
    # 2. Test products (no JWT required)
    print("\n2. Test products (no JWT)...")
    response = requests.get(f"{BASE_URL}/products")
    print(f"Status: {response.status_code}")
    
    # 3. Test products with JWT
    print("\n3. Test products with JWT...")
    headers = {"Authorization": f"Bearer {token}"}
    response = requests.get(f"{BASE_URL}/products", headers=headers)
    print(f"Status: {response.status_code}")
    
    # 4. Test orders with JWT
    print("\n4. Test orders with JWT...")
    order_data = {
        "items": [{"product_id": 1, "quantity": 1}],
        "customer_name": "Test",
        "customer_phone": "+254700000000",
        "payment_method": "cash"
    }
    response = requests.post(f"{BASE_URL}/orders", json=order_data, headers=headers)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.text}")

if __name__ == "__main__":
    test_simple()
