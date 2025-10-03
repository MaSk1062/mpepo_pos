#!/usr/bin/env python3
"""
Decode JWT token to see the payload
"""

import requests
import json
import base64

BASE_URL = "http://localhost:5000/api"

def decode_jwt_payload(token):
    """Decode JWT payload without verification"""
    try:
        # Split the token
        parts = token.split('.')
        if len(parts) != 3:
            print("Invalid JWT format")
            return None
        
        # Decode the payload (middle part)
        payload = parts[1]
        
        # Add padding if needed
        missing_padding = len(payload) % 4
        if missing_padding:
            payload += '=' * (4 - missing_padding)
        
        # Decode base64
        decoded = base64.b64decode(payload)
        payload_dict = json.loads(decoded)
        
        return payload_dict
    except Exception as e:
        print(f"Error decoding JWT: {e}")
        return None

def test_jwt_payload():
    """Test JWT payload"""
    print("=== JWT Payload Analysis ===")
    
    # 1. Login and get token
    print("1. Login...")
    login_data = {"username": "admin", "password": "admin123"}
    response = requests.post(f"{BASE_URL}/login", json=login_data)
    
    if response.status_code != 200:
        print(f"Login failed: {response.text}")
        return
    
    token = response.json()['access_token']
    print(f"Token: {token[:50]}...")
    
    # 2. Decode payload
    print("\n2. Decoding JWT payload...")
    payload = decode_jwt_payload(token)
    if payload:
        print("JWT Payload:")
        for key, value in payload.items():
            print(f"  {key}: {value}")
    
    # 3. Check if 'sub' field is correct
    if payload and 'sub' in payload:
        print(f"\nSubject (sub): {payload['sub']} (type: {type(payload['sub'])})")
        if isinstance(payload['sub'], int):
            print("  Subject is an integer - this might be the issue!")
        elif isinstance(payload['sub'], str):
            print("  Subject is a string - this should be fine")
        else:
            print(f"  Subject is {type(payload['sub'])} - unexpected type")

if __name__ == "__main__":
    test_jwt_payload()
