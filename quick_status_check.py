#!/usr/bin/env python3
"""
🔍 Verificación completa del estado del sistema
Prueba el sistema antes y después de hacer una devolución para detectar cambios
"""

import requests
import json
import time

# Credenciales correctas
USERNAME = "admin@erp.com"
PASSWORD = "admin123"
BASE_URL = "http://localhost:8000/api/v1"

def get_token():
    """Obtener token de autenticación"""
    response = requests.post(
        f"{BASE_URL}/auth/login",
        data={"username": USERNAME, "password": PASSWORD},
        headers={"Content-Type": "application/x-www-form-urlencoded"}
    )
    
    if response.status_code == 200:
        return response.json()["access_token"]
    else:
        print(f"❌ Error de autenticación: {response.status_code}")
        return None

def get_system_status(token):
    """Obtener estado completo del sistema"""
    headers = {"Authorization": f"Bearer {token}"}
    status = {}
    
    # Resguardos
    response = requests.get(f"{BASE_URL}/custody/", headers=headers)
    if response.status_code == 200:
        custodies = response.json()
        status['custodies'] = {
            'total': len(custodies),
            'active': [c for c in custodies if c.get("status") == "activo"],
            'returned': [c for c in custodies if c.get("status") == "devuelto"]
        }
    
    # Activos
    response = requests.get(f"{BASE_URL}/inventory/assets/", headers=headers)
    if response.status_code == 200:
        assets = response.json()
        status['assets'] = {
            'total': len(assets),
            'available': [a for a in assets if a.get("status") == "disponible"],
            'assigned': [a for a in assets if a.get("status") == "asignado"]
        }
    
    return status

def print_status(status, title):
    """Imprimir estado del sistema"""
    print(f"\n{title}")
    print("=" * len(title))
    
    if 'custodies' in status:
        c = status['custodies']
        print(f"� Resguardos:")
        print(f"   📦 Activos: {len(c['active'])}")
        print(f"   ✅ Devueltos: {len(c['returned'])}")
        print(f"   📊 Total: {c['total']}")
        
        if c['active']:
            print(f"   🔄 Resguardos activos:")
            for custody in c['active']:
                asset_codes = custody.get('asset_codes', [])
                print(f"     - {custody.get('custody_id')}: {len(asset_codes)} activos - {custody.get('employee_name')}")
                for code in asset_codes:
                    print(f"       • {code}")
    
    if 'assets' in status:
        a = status['assets']
        print(f"\n📦 Activos:")
        print(f"   ✅ Disponibles: {len(a['available'])}")
        print(f"   📋 Asignados: {len(a['assigned'])}")
        print(f"   📊 Total: {a['total']}")
        
        print(f"   📝 Lista de disponibles:")
        for i, asset in enumerate(a['available'], 1):
            print(f"     {i}. {asset.get('asset_code')}: {asset.get('name')}")

def do_partial_return(token, custody_id, asset_code):
    """Hacer una devolución parcial"""
    headers = {"Authorization": f"Bearer {token}"}
    payload = {
        "returned_asset_ids": [asset_code],
        "notes": "Prueba automatizada de devolución"
    }
    
    response = requests.post(
        f"{BASE_URL}/custody/{custody_id}/partial-return",
        json=payload,
        headers=headers
    )
    
    return response.status_code == 200, response

def main():
    print("🧪 PRUEBA COMPLETA: Sistema de Devolución de Resguardos")
    print("📋 Comparación ANTES vs DESPUÉS de devolución")
    print()
    
    # 1. Autenticación
    print("🔐 Autenticando...")
    token = get_token()
    if not token:
        return
    print("✅ Autenticación exitosa")
    
    # 2. Estado inicial
    print("\n📊 Obteniendo estado inicial...")
    status_before = get_system_status(token)
    print_status(status_before, "🔍 ESTADO INICIAL")
    
    # 3. Buscar un resguardo activo para probar
    active_custodies = status_before.get('custodies', {}).get('active', [])
    if not active_custodies:
        print("\n⚠️  No hay resguardos activos para probar")
        return
    
    # Tomar el primer resguardo activo
    custody = active_custodies[0]
    custody_id = custody.get('custody_id')
    asset_codes = custody.get('asset_codes', [])
    
    if not asset_codes:
        print(f"\n⚠️  El resguardo {custody_id} no tiene activos")
        return
    
    asset_to_return = asset_codes[0]
    
    print(f"\n🧪 Realizando devolución parcial...")
    print(f"   📋 Resguardo: {custody_id}")
    print(f"   📦 Activo a devolver: {asset_to_return}")
    print(f"   👤 Empleado: {custody.get('employee_name')}")
    
    # 4. Hacer devolución
    success, response = do_partial_return(token, custody_id, asset_to_return)
    
    if success:
        print("✅ Devolución realizada exitosamente")
        result = response.json()
        print(f"   � Resultado: {result}")
    else:
        print(f"❌ Error en devolución: {response.status_code}")
        print(f"   📝 Respuesta: {response.text}")
        return
    
    # 5. Esperar un momento para que se procese
    print("\n⏳ Esperando actualización del sistema...")
    time.sleep(2)
    
    # 6. Estado después
    print("\n📊 Obteniendo estado después...")
    status_after = get_system_status(token)
    print_status(status_after, "🔍 ESTADO DESPUÉS")
    
    # 7. Comparación
    print("\n📈 COMPARACIÓN DE CAMBIOS")
    print("=" * 25)
    
    before_available = len(status_before.get('assets', {}).get('available', []))
    after_available = len(status_after.get('assets', {}).get('available', []))
    
    before_active_custodies = len(status_before.get('custodies', {}).get('active', []))
    after_active_custodies = len(status_after.get('custodies', {}).get('active', []))
    
    print(f"📦 Activos disponibles: {before_available} → {after_available} (Δ: {after_available - before_available:+d})")
    print(f"📋 Resguardos activos: {before_active_custodies} → {after_active_custodies} (Δ: {after_active_custodies - before_active_custodies:+d})")
    
    # Verificar si el activo devuelto está ahora disponible
    after_available_codes = [a.get('asset_code') for a in status_after.get('assets', {}).get('available', [])]
    
    if asset_to_return in after_available_codes:
        print(f"✅ El activo {asset_to_return} está ahora DISPONIBLE")
    else:
        print(f"❌ El activo {asset_to_return} NO está disponible")
        print(f"   📝 Activos disponibles actuales: {after_available_codes}")
    
    print("\n� CONCLUSIÓN:")
    if after_available > before_available:
        print("✅ La devolución funcionó correctamente - Los activos aumentaron")
    elif after_available == before_available:
        print("⚠️  Posible problema - Los activos disponibles no cambiaron")
    else:
        print("❌ Error - Los activos disponibles disminuyeron")

if __name__ == "__main__":
    main()
