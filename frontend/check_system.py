#!/usr/bin/env python3

import subprocess
import sys
import time
import os
from pathlib import Path

def run_command(command, cwd=None, background=False):
    """Run a command and return the process"""
    try:
        if background:
            process = subprocess.Popen(
                command,
                shell=True,
                cwd=cwd,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE
            )
            return process
        else:
            result = subprocess.run(
                command,
                shell=True,
                cwd=cwd,
                capture_output=True,
                text=True,
                timeout=120
            )
            return result
    except Exception as e:
        print(f"Error running command: {e}")
        return None

def check_flutter():
    """Check if Flutter is working"""
    print("🔍 Checking Flutter installation...")
    result = run_command("flutter doctor --version")
    if result and result.returncode == 0:
        print("✅ Flutter is installed")
        print(result.stdout.strip())
        return True
    else:
        print("❌ Flutter not found or not working")
        return False

def check_backend():
    """Check if backend is running"""
    print("🔍 Checking backend...")
    try:
        import requests
        response = requests.get("http://localhost:8000/docs", timeout=5)
        if response.status_code == 200:
            print("✅ Backend is running at http://localhost:8000")
            return True
    except:
        pass
    
    print("❌ Backend not running")
    return False

def start_frontend():
    """Start Flutter frontend"""
    print("🚀 Starting Flutter frontend...")
    
    # First, check if we can analyze the code
    print("📊 Analyzing Flutter code...")
    result = run_command("flutter analyze", cwd=".")
    if result:
        if result.returncode == 0:
            print("✅ Flutter code analysis passed")
        else:
            print("⚠️ Flutter analysis warnings:")
            print(result.stdout)
            print(result.stderr)
    
    # Try to build for web
    print("🏗️ Building Flutter for web...")
    result = run_command("flutter build web", cwd=".")
    if result and result.returncode == 0:
        print("✅ Flutter web build successful")
        print("🌐 You can now serve the web app from build/web/")
        return True
    else:
        print("❌ Flutter web build failed")
        if result:
            print(result.stdout)
            print(result.stderr)
        return False

def main():
    print("🚀 ERP System Status Check")
    print("=" * 50)
    
    # Check current directory
    current_dir = Path.cwd()
    print(f"📁 Current directory: {current_dir}")
    
    # Check if we're in the right directory
    if not (current_dir / "pubspec.yaml").exists():
        print("❌ Not in Flutter project directory")
        print("Please run this script from the frontend directory")
        return
    
    # Check Flutter
    if not check_flutter():
        return
    
    # Check backend
    backend_running = check_backend()
    
    # Try to start frontend
    if start_frontend():
        print("\n🎉 Success! Your ERP system is ready!")
        print("=" * 50)
        if backend_running:
            print("✅ Backend: http://localhost:8000")
            print("✅ API Docs: http://localhost:8000/docs")
        print("✅ Frontend: Compiled successfully")
        print("\nTo serve the frontend manually:")
        print("cd build/web && python -m http.server 3000")
        print("Then open: http://localhost:3000")
    else:
        print("\n❌ Frontend build failed")

if __name__ == "__main__":
    main()
