#!/usr/bin/env python3
"""
Test script for the Port Checker application
Run this to verify the port checking functionality works correctly
"""

import socket
import time
from app import check_port

def test_port_check():
    """Test the port checking functionality with common ports"""
    
    test_cases = [
        ("google.com", 80),      # HTTP
        ("google.com", 443),     # HTTPS
        ("8.8.8.8", 53),        # DNS
        ("127.0.0.1", 80),      # Localhost
        ("192.168.1.1", 22),    # Common router SSH port
    ]
    
    print("Testing Port Checker Application")
    print("=" * 50)
    
    for ip, port in test_cases:
        print(f"\nTesting {ip}:{port}")
        print("-" * 30)
        
        try:
            is_open, response_time, error = check_port(ip, port)
            
            if is_open:
                print(f"✅ Port {port} is OPEN on {ip}")
                print(f"   Response time: {response_time} ms")
            else:
                print(f"❌ Port {port} is CLOSED on {ip}")
                if error:
                    print(f"   Error: {error}")
                    
        except Exception as e:
            print(f"❌ Error testing {ip}:{port} - {str(e)}")
    
    print("\n" + "=" * 50)
    print("Test completed!")

if __name__ == "__main__":
    test_port_check()
