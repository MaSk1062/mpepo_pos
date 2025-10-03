#!/usr/bin/env python3
"""
Debug JWT token issues
"""

import requests
import json

BASE_URL = "http://localhost:5000/api"

def debug_jwt():
    """Debug JWT token issues"""
    print("=== JWT Debug Test ===")
    
    # 1. Login and get token
    print("1. Testing login...")
    login_data = {
        "username": "admin",
        "password": "admin123"
    }
    
    response = requests.post(f"{BASE_URL}/login", json=login_data)
    print(f"   Status: {response.status_code}")
    print(f"   Response: {response.text}")
    
    if response.status_code != 200:
        return
    
    data = response.json()
    token = data.get('access_token')
    print(f"   Token: {token[:50]}...")
    
    # 2. Test token with different header formats
    print("\n2. Testing token formats...")
    
    # Format 1: Bearer token
    headers1 = {"Authorization": f"Bearer {token}"}
    print(f"   Format 1 - Bearer: {headers1}")
    
    # Format 2: Just token
    headers2 = {"Authorization": token}
    print(f"   Format 2 - Direct: {headers2}")
    
    # Format 3: JWT token
    headers3 = {"Authorization": f"JWT {token}"}
    print(f"   Format 3 - JWT: {headers3}")
    
    # Test each format with a simple protected endpoint
    for i, headers in enumerate([headers1, headers2, headers3], 1):
        print(f"\n   Testing format {i}...")
        try:
            response = requests.get(f"{BASE_URL}/products", headers=headers)
            print(f"     Status: {response.status_code}")
            if response.status_code != 200:
                print(f"     Error: {response.text}")
            else:
                print(f"     Success!")
        except Exception as e:
            print(f"     Exception: {e}")
    
    # 3. Test token with orders endpoint
    print("\n3. Testing orders endpoint with Bearer token...")
    headers = {"Authorization": f"Bearer {token}"}
    
    order_data = {
        "items": [{"product_id": 1, "quantity": 1}],
        "customer_name": "Test Customer",
        "customer_phone": "+254700000000",
        "payment_method": "cash"
    }
    
    response = requests.post(f"{BASE_URL}/orders", json=order_data, headers=headers)
    print(f"   Status: {response.status_code}")
    print(f"   Response: {response.text}")

if __name__ == "__main__":
    debug_jwt()
