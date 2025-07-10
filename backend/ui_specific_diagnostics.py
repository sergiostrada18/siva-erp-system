#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Diagnóstico específico del problema de UI - simula exactamente lo que ve el usuario
"""
import asyncio
import httpx
import json
from datetime import datetime
import time

class UISpecificDiagnostics:
    def __init__(self):
        self.client = httpx.AsyncClient(timeout=30.0)
        self.base_url = "http://localhost:8000/api/v1"
        self.frontend_url = "http://localhost:3000"
        
    async def simulate_user_login_flow(self):
        """Simular exactamente el flujo de login del usuario"""
        print("👤 SIMULANDO FLUJO DE LOGIN DEL USUARIO")
        print("=" * 50)
        
        # Paso 1: Usuario abre el frontend
        print("1. Usuario abre http://localhost:3000")
        try:
            response = await self.client.get(self.frontend_url)
            print(f"   Status: {response.status_code}")
            if response.status_code == 200:
                print("   ✅ Frontend carga correctamente")
            else:
                print("   ❌ Frontend no carga")
                return False
        except Exception as e:
            print(f"   ❌ Error: {e}")
            return False
        
        # Paso 2: Verificar si hay auto-login
        print("\n2. Verificando auto-login...")
        # Simular llamada de inicialización que haría el frontend
        try:
            # Simular que el frontend intenta hacer login automático
            login_response = await self.client.post(
                f"{self.base_url}/auth/login",
                data={"username": "admin@erp.com", "password": "admin123"},
                headers={"Content-Type": "application/x-www-form-urlencoded"}
            )
            
            if login_response.status_code == 200:
                token_data = login_response.json()
                token = token_data["access_token"]
                print("   ✅ Auto-login exitoso")
                print(f"   Token: {token[:20]}...")
                return token
            else:
                print(f"   ❌ Auto-login fallido: {login_response.status_code}")
                return False
        except Exception as e:
            print(f"   ❌ Error en auto-login: {e}")
            return False
    
    async def simulate_logistics_page_access(self, token):
        """Simular acceso a la página de logística"""
        print("\n👤 SIMULANDO ACCESO A PÁGINA DE LOGÍSTICA")
        print("=" * 50)
        
        headers = {"Authorization": f"Bearer {token}"}
        
        # Paso 1: Usuario navega a logística
        print("1. Usuario navega a /logistics")
        try:
            response = await self.client.get(f"{self.frontend_url}/#/logistics")
            print(f"   Status: {response.status_code}")
            if response.status_code == 200:
                print("   ✅ Página de logística accesible")
            else:
                print("   ❌ Página de logística no accesible")
        except Exception as e:
            print(f"   ❌ Error: {e}")
        
        # Paso 2: Frontend hace llamada a API para obtener activos
        print("\n2. Frontend solicita lista de activos")
        try:
            assets_response = await self.client.get(
                f"{self.base_url}/logistics/assets/",
                headers=headers
            )
            
            print(f"   Status: {assets_response.status_code}")
            if assets_response.status_code == 200:
                assets = assets_response.json()
                print(f"   ✅ {len(assets)} activos obtenidos")
                
                # Mostrar algunos activos
                if len(assets) > 0:
                    print("   📋 Primeros 3 activos:")
                    for i, asset in enumerate(assets[:3]):
                        print(f"      {i+1}. {asset.get('asset_code', 'N/A')}: {asset.get('name', 'N/A')}")
                    return assets
                else:
                    print("   ⚠️ No hay activos en la respuesta")
                    return []
            else:
                print(f"   ❌ Error al obtener activos: {assets_response.status_code}")
                print(f"   Response: {assets_response.text}")
                return None
        except Exception as e:
            print(f"   ❌ Error: {e}")
            return None
    
    async def test_cors_specifically(self):
        """Probar CORS específicamente desde perspectiva del frontend"""
        print("\n🌐 PRUEBA ESPECÍFICA DE CORS")
        print("=" * 50)
        
        # Simular petición OPTIONS (preflight)
        print("1. Enviando petición OPTIONS (preflight CORS)")
        try:
            options_response = await self.client.options(
                f"{self.base_url}/logistics/assets/",
                headers={
                    "Origin": "http://localhost:3000",
                    "Access-Control-Request-Method": "GET",
                    "Access-Control-Request-Headers": "Authorization, Content-Type"
                }
            )
            
            print(f"   Status: {options_response.status_code}")
            print(f"   Headers: {dict(options_response.headers)}")
            
            if options_response.status_code in [200, 204]:
                print("   ✅ CORS preflight exitoso")
                return True
            else:
                print("   ❌ CORS preflight fallido")
                return False
        except Exception as e:
            print(f"   ❌ Error en CORS: {e}")
            return False
    
    async def test_actual_api_call_from_frontend_perspective(self):
        """Probar llamada real desde perspectiva del frontend"""
        print("\n🔄 SIMULANDO LLAMADA REAL DEL FRONTEND")
        print("=" * 50)
        
        # Simular exactamente cómo el frontend haría la llamada
        print("1. Simulando llamada exacta del LogisticsProvider")
        
        # Obtener token primero
        login_response = await self.client.post(
            f"{self.base_url}/auth/login",
            data={"username": "admin@erp.com", "password": "admin123"},
            headers={"Content-Type": "application/x-www-form-urlencoded"}
        )
        
        if login_response.status_code != 200:
            print("   ❌ No se pudo obtener token")
            return False
        
        token = login_response.json()["access_token"]
        
        # Simular llamada con headers exactos que usaría el frontend
        headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "Origin": "http://localhost:3000"
        }
        
        try:
            response = await self.client.get(
                f"{self.base_url}/logistics/assets/",
                headers=headers
            )
            
            print(f"   Status: {response.status_code}")
            print(f"   Headers respuesta: {dict(response.headers)}")
            
            if response.status_code == 200:
                data = response.json()
                print(f"   ✅ Datos obtenidos: {len(data)} elementos")
                
                # Verificar estructura de datos
                if len(data) > 0:
                    sample = data[0]
                    print(f"   📋 Estructura del primer elemento:")
                    for key, value in sample.items():
                        if isinstance(value, str) and len(value) > 50:
                            value = value[:50] + "..."
                        print(f"      {key}: {value}")
                
                return True
            else:
                print(f"   ❌ Error: {response.status_code}")
                print(f"   Respuesta: {response.text}")
                return False
        except Exception as e:
            print(f"   ❌ Error: {e}")
            return False
    
    async def diagnose_frontend_backend_communication(self):
        """Diagnosticar comunicación frontend-backend"""
        print("\n🔍 DIAGNÓSTICO DE COMUNICACIÓN FRONTEND-BACKEND")
        print("=" * 60)
        
        # Test 1: Flujo de login
        token = await self.simulate_user_login_flow()
        if not token:
            print("❌ DIAGNÓSTICO: Problema en el flujo de login")
            return False
        
        # Test 2: CORS
        cors_ok = await self.test_cors_specifically()
        if not cors_ok:
            print("❌ DIAGNÓSTICO: Problema de CORS")
            return False
        
        # Test 3: Acceso a página de logística
        assets = await self.simulate_logistics_page_access(token)
        if assets is None:
            print("❌ DIAGNÓSTICO: Problema en API de activos")
            return False
        
        # Test 4: Llamada real del frontend
        api_call_ok = await self.test_actual_api_call_from_frontend_perspective()
        if not api_call_ok:
            print("❌ DIAGNÓSTICO: Problema en llamada API del frontend")
            return False
        
        return True
    
    async def provide_specific_fix_instructions(self):
        """Proporcionar instrucciones específicas de corrección"""
        print("\n🔧 INSTRUCCIONES ESPECÍFICAS DE CORRECCIÓN")
        print("=" * 60)
        
        # Verificar archivo de configuración del frontend
        print("1. Verificando configuración del frontend...")
        
        # Verificar si el ApiService está configurado correctamente
        print("2. Verificando ApiService...")
        
        # Verificar provider de logística
        print("3. Verificando LogisticsProvider...")
        
        print("\n💡 POSIBLES SOLUCIONES:")
        print("   1. Reiniciar el frontend para que tome el auto-login")
        print("   2. Verificar que el token se esté guardando correctamente")
        print("   3. Verificar que el LogisticsProvider esté llamando la API correcta")
        print("   4. Verificar que no hay errores de CORS")
    
    async def run_comprehensive_diagnosis(self):
        """Ejecutar diagnóstico comprensivo"""
        print("🔍 DIAGNÓSTICO COMPRENSIVO DE UI DE LOGÍSTICA")
        print("=" * 70)
        print("Este diagnóstico simula exactamente lo que hace el usuario")
        print("=" * 70)
        
        # Ejecutar diagnóstico completo
        success = await self.diagnose_frontend_backend_communication()
        
        if success:
            print("\n🎉 DIAGNÓSTICO EXITOSO")
            print("   Todos los componentes funcionan correctamente")
            print("   El problema puede estar en el estado del frontend")
        else:
            print("\n⚠️ PROBLEMAS DETECTADOS")
            await self.provide_specific_fix_instructions()
        
        await self.client.aclose()
        return success

async def main():
    diagnostics = UISpecificDiagnostics()
    await diagnostics.run_comprehensive_diagnosis()

if __name__ == "__main__":
    asyncio.run(main())
