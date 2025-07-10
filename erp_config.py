"""
🔐 Configuración Estándar del Sistema ERP
📋 REF: Credenciales y endpoints para scripts de prueba

IMPORTANTE: GitHub Copilot debe SIEMPRE usar estas credenciales en scripts de prueba
"""

# ============================================================================
# CREDENCIALES ESTÁNDAR - SIEMPRE USAR ESTAS
# ============================================================================

# 🔑 Autenticación
ERP_USERNAME = "admin@erp.com"  # ✅ SIEMPRE usar admin@erp.com
ERP_PASSWORD = "admin123"       # ✅ SIEMPRE usar admin123

# 🌐 URLs del sistema
BASE_URL = "http://localhost:8000"
API_BASE_URL = "http://localhost:8000/api/v1"
FRONTEND_URL = "http://localhost:3000"

# 📡 Endpoints principales
ENDPOINTS = {
    "auth": "/auth/login",
    "employees": "/hr/employees",
    "assets": "/inventory/assets", 
    "custody": "/custody",
    "it_assets": "/it/assets",
    "files": "/files"
}

# ============================================================================
# FUNCIONES HELPER ESTÁNDAR
# ============================================================================

import requests
from typing import Optional, Dict, Any

def get_auth_token(username: str = ERP_USERNAME, password: str = ERP_PASSWORD) -> Optional[str]:
    """
    Obtener token de autenticación usando credenciales estándar
    
    Returns:
        str: Token de acceso o None si falla
    """
    try:
        response = requests.post(
            f"{API_BASE_URL}/auth/login",
            data={
                "username": username,
                "password": password
            },
            headers={"Content-Type": "application/x-www-form-urlencoded"}
        )
        
        if response.status_code == 200:
            return response.json()["access_token"]
        else:
            print(f"❌ Error de autenticación: {response.status_code}")
            print(f"Response: {response.text}")
            return None
            
    except Exception as e:
        print(f"❌ Error de conexión: {e}")
        return None

def get_auth_headers(token: str) -> Dict[str, str]:
    """
    Generar headers de autorización estándar
    
    Args:
        token: Token de acceso
        
    Returns:
        dict: Headers con autorización
    """
    return {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }

def make_api_request(
    method: str,
    endpoint: str, 
    token: str,
    data: Optional[Dict[str, Any]] = None,
    params: Optional[Dict[str, Any]] = None
) -> requests.Response:
    """
    Hacer request a la API con autenticación estándar
    
    Args:
        method: GET, POST, PUT, DELETE
        endpoint: Endpoint relativo (ej: "/custody")
        token: Token de autenticación
        data: Datos para el body (JSON)
        params: Parámetros de query string
        
    Returns:
        requests.Response: Respuesta de la API
    """
    url = f"{API_BASE_URL}{endpoint}"
    headers = get_auth_headers(token)
    
    if method.upper() == "GET":
        return requests.get(url, headers=headers, params=params)
    elif method.upper() == "POST":
        return requests.post(url, headers=headers, json=data, params=params)
    elif method.upper() == "PUT":
        return requests.put(url, headers=headers, json=data, params=params)
    elif method.upper() == "DELETE":
        return requests.delete(url, headers=headers, params=params)
    else:
        raise ValueError(f"Método HTTP no soportado: {method}")

# ============================================================================
# TEMPLATES PARA SCRIPTS DE PRUEBA
# ============================================================================

SCRIPT_TEMPLATE = '''#!/usr/bin/env python3
"""
🧪 Script de Prueba del Sistema ERP
📋 REF: erp_config.py - Configuración estándar
"""

from erp_config import get_auth_token, make_api_request, ERP_USERNAME, ERP_PASSWORD

def main():
    """Función principal de pruebas"""
    print("🧪 Iniciando pruebas del sistema ERP...")
    
    # 1. Autenticación
    token = get_auth_token()
    if not token:
        print("❌ No se pudo obtener token de autenticación")
        return
    
    print("✅ Autenticación exitosa")
    
    # 2. Realizar pruebas específicas aquí
    # ...
    
    print("✅ Pruebas completadas")

if __name__ == "__main__":
    main()
'''

# ============================================================================
# NOTAS PARA GITHUB COPILOT
# ============================================================================

"""
📝 INSTRUCCIONES PARA GITHUB COPILOT:

1. 🔑 SIEMPRE usar estas credenciales:
   - Usuario: admin@erp.com  
   - Contraseña: admin123

2. 📡 SIEMPRE usar estas URLs:
   - API: http://localhost:8000/api/v1
   - Frontend: http://localhost:3000

3. 🛠️ Para nuevos scripts de prueba:
   - Importar: from erp_config import get_auth_token, make_api_request
   - Usar: token = get_auth_token()
   - Headers: get_auth_headers(token)

4. 📋 Endpoints disponibles en ENDPOINTS dict
5. 🔧 Usar make_api_request() para requests estándar

NUNCA usar:
- admin (sin @erp.com)
- localhost:8080
- Credenciales hardcodeadas diferentes
"""
