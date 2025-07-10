#!/usr/bin/env python3

import webbrowser
import time
import subprocess
import sys
import os

def check_backend():
    """Check if backend is running"""
    import requests
    try:
        response = requests.get("http://localhost:8000/docs")
        return response.status_code == 200
    except:
        return False

def start_flutter():
    """Start Flutter web application"""
    print("🚀 Starting Flutter web application...")
    
    # Change to frontend directory
    os.chdir("../frontend")
    
    # Start Flutter
    try:
        subprocess.run([
            "flutter", "run", "-d", "chrome", "--web-port=3000"
        ], check=True)
    except subprocess.CalledProcessError as e:
        print(f"❌ Error starting Flutter: {e}")
        return False
    except FileNotFoundError:
        print("❌ Flutter not found. Please install Flutter first.")
        return False
    
    return True

def main():
    print("🏃 ERP System Launcher")
    print("=" * 50)
    
    # Check if backend is running
    if not check_backend():
        print("❌ Backend not running at http://localhost:8000")
        print("Please start the backend with:")
        print("cd backend && python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000")
        return
    
    print("✅ Backend is running at http://localhost:8000")
    
    # Open API documentation
    print("🌐 Opening API documentation...")
    webbrowser.open("http://localhost:8000/docs")
    
    # Start Flutter
    if "--flutter" in sys.argv:
        start_flutter()
    else:
        print("🌐 Opening frontend would start here...")
        print("To start Flutter, run: python launcher.py --flutter")
        print("Or manually: cd frontend && flutter run -d chrome --web-port=3000")

if __name__ == "__main__":
    main()
