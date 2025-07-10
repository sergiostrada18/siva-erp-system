#!/usr/bin/env python3
"""
Simular exactamente las llamadas que hace el frontend Flutter
"""

import requests
import json

def simulate_flutter_requests():
    """Simular las llamadas exactas del frontend"""
    
    print("🔐 1. Simulando login desde Flutter...")
    # Login (como lo haría Flutter)
    login_response = requests.post(
        "http://localhost:8000/api/v1/auth/login",
        data={"username": "admin@erp.com", "password": "admin123"},
        headers={"Content-Type": "application/x-www-form-urlencoded"}
    )
    
    if login_response.status_code != 200:
        print(f"❌ Login falló: {login_response.text}")
        return
    
    token = login_response.json()["access_token"]
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    print("✅ Login exitoso")
    
    # 2. Simular llamada de custody management screen
    print("\n📱 2. Simulando CustodyManagementScreen.fetchCustodyRecords()...")
    try:
        # Esta es la llamada exacta que hace CustodyProvider.fetchCustodyRecords()
        params = {
            'skip': 0,
            'limit': 100,
            'include_asset_details': True
        }
        
        response = requests.get(
            "http://localhost:8000/api/v1/custody/",
            params=params,
            headers=headers
        )
        
        print(f"Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Recibidos {len(data)} resguardos")
            
            # Verificar que se puedan parsear como objetos Custody
            print("\n🔍 Verificando formato para modelo Custody...")
            for i, custody in enumerate(data[:2]):  # Solo los primeros 2
                print(f"   Resguardo {i+1}:")
                print(f"   - custody_id: {custody.get('custody_id')}")
                print(f"   - employee_id: {custody.get('employee_id')}")
                print(f"   - status: {custody.get('status')}")
                print(f"   - assignment_date: {custody.get('assignment_date')}")
                print(f"   - assets: {len(custody.get('assets', []))}")
                
                # Verificar assets
                assets = custody.get('assets', [])
                if assets:
                    print(f"   - primer asset: {assets[0].get('asset_code')} - {assets[0].get('status')}")
        else:
            print(f"❌ Error: {response.status_code} - {response.text}")
            
    except Exception as e:
        print(f"❌ Error en request: {e}")
    
    # 3. Simular llamada de employee detail screen
    print("\n👤 3. Simulando EmployeeDetailScreen.getEmployeeCustody()...")
    try:
        # Esta es la llamada exacta que hace CustodyProvider.getEmployeeCustody()
        params = {
            'include_history': True
        }
        
        response = requests.get(
            "http://localhost:8000/api/v1/custody/employee/EMP001",
            params=params,
            headers=headers
        )
        
        print(f"Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Recibidos {len(data)} resguardos del empleado")
            
            if data:
                custody = data[0]
                print(f"   - custody_id: {custody.get('custody_id')}")
                print(f"   - status: {custody.get('status')}")
                print(f"   - assets: {len(custody.get('assets', []))}")
        else:
            print(f"❌ Error: {response.status_code} - {response.text}")
            
    except Exception as e:
        print(f"❌ Error en employee request: {e}")
        
    # 4. Verificar estructura JSON exacta
    print("\n📋 4. Verificando estructura JSON completa...")
    try:
        response = requests.get("http://localhost:8000/api/v1/custody/", headers=headers)
        if response.status_code == 200:
            data = response.json()
            if data:
                print("Estructura del primer resguardo:")
                print(json.dumps(data[0], indent=2, default=str))
    except Exception as e:
        print(f"❌ Error obteniendo estructura: {e}")

if __name__ == "__main__":
    simulate_flutter_requests()
