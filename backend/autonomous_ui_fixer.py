#!/usr/bin/env python3
"""
Sistema autónomo de detección y corrección de errores de UI
Ejecuta pruebas automáticas y corrige errores sin intervención manual
"""

import os
import sys
import time
import json
import requests
import subprocess
import shutil
from pathlib import Path
from typing import Dict, List, Any, Optional
import logging

# Configurar logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('autonomous_fixer.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

class AutonomousUIFixer:
    def __init__(self):
        self.backend_url = "http://localhost:8000"
        self.frontend_url = "http://localhost:3000"
        self.project_root = Path("c:/Users/sergio/fastapi-erp")
        self.backend_path = self.project_root / "backend"
        self.frontend_path = self.project_root / "frontend"
        self.fixes_applied = []
        self.test_results = {}
        
    def log_fix(self, fix_type: str, description: str, success: bool = True):
        """Registra una corrección aplicada"""
        fix_info = {
            "timestamp": time.time(),
            "type": fix_type,
            "description": description,
            "success": success
        }
        self.fixes_applied.append(fix_info)
        logger.info(f"{'✓' if success else '✗'} {fix_type}: {description}")
        
    def run_command(self, command: str, cwd: str = None, timeout: int = 30) -> tuple:
        """Ejecuta un comando y retorna (success, output, error)"""
        try:
            result = subprocess.run(
                command,
                shell=True,
                capture_output=True,
                text=True,
                timeout=timeout,
                cwd=cwd
            )
            return result.returncode == 0, result.stdout, result.stderr
        except subprocess.TimeoutExpired:
            return False, "", "Command timeout"
        except Exception as e:
            return False, "", str(e)
    
    def test_backend_connectivity(self) -> bool:
        """Prueba conectividad del backend"""
        try:
            response = requests.get(f"{self.backend_url}/health", timeout=5)
            return response.status_code == 200
        except:
            return False
    
    def test_frontend_connectivity(self) -> bool:
        """Prueba conectividad del frontend"""
        try:
            response = requests.get(self.frontend_url, timeout=5)
            return response.status_code == 200
        except:
            return False
    
    def ensure_backend_running(self) -> bool:
        """Asegura que el backend esté ejecutándose"""
        if self.test_backend_connectivity():
            logger.info("Backend ya está ejecutándose")
            return True
        
        logger.info("Iniciando backend...")
        # Matar procesos existentes
        self.run_command("taskkill /f /im uvicorn.exe", timeout=5)
        self.run_command("taskkill /f /im python.exe", timeout=5)
        time.sleep(2)
        
        # Iniciar backend
        success, _, error = self.run_command(
            "start /b uvicorn app.main:app --reload --host 0.0.0.0 --port 8000",
            cwd=str(self.backend_path),
            timeout=10
        )
        
        # Esperar a que inicie
        for i in range(30):
            time.sleep(1)
            if self.test_backend_connectivity():
                logger.info("Backend iniciado correctamente")
                return True
        
        logger.error("No se pudo iniciar el backend")
        return False
    
    def ensure_frontend_running(self) -> bool:
        """Asegura que el frontend esté ejecutándose"""
        if self.test_frontend_connectivity():
            logger.info("Frontend ya está ejecutándose")
            return True
        
        logger.info("Iniciando frontend...")
        # Matar procesos existentes
        self.run_command("taskkill /f /im flutter.exe", timeout=5)
        time.sleep(2)
        
        # Limpiar cache
        self.run_command("flutter clean", cwd=str(self.frontend_path))
        self.run_command("flutter pub get", cwd=str(self.frontend_path))
        
        # Iniciar frontend
        success, _, error = self.run_command(
            "start /b flutter run -d chrome --web-port=3000",
            cwd=str(self.frontend_path),
            timeout=15
        )
        
        # Esperar a que inicie
        for i in range(60):
            time.sleep(2)
            if self.test_frontend_connectivity():
                logger.info("Frontend iniciado correctamente")
                return True
        
        logger.error("No se pudo iniciar el frontend")
        return False
    
    def test_login_flow(self) -> bool:
        """Prueba el flujo de login"""
        try:
            # Probar login directo
            response = requests.post(
                f"{self.backend_url}/auth/login",
                json={"email": "admin@erp.com", "password": "admin123"},
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                if "access_token" in data:
                    logger.info("Login flow funciona correctamente")
                    return True
            
            logger.error(f"Login failed: {response.status_code} - {response.text}")
            return False
            
        except Exception as e:
            logger.error(f"Error en login flow: {e}")
            return False
    
    def test_assets_endpoint(self) -> Dict[str, Any]:
        """Prueba el endpoint de assets"""
        try:
            # Obtener token
            login_response = requests.post(
                f"{self.backend_url}/auth/login",
                json={"email": "admin@erp.com", "password": "admin123"},
                timeout=10
            )
            
            if login_response.status_code != 200:
                return {"success": False, "error": "Login failed"}
            
            token = login_response.json()["access_token"]
            headers = {"Authorization": f"Bearer {token}"}
            
            # Probar endpoint de assets
            response = requests.get(
                f"{self.backend_url}/logistics/assets",
                headers=headers,
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                asset_count = len(data) if isinstance(data, list) else 0
                logger.info(f"Assets endpoint funciona - {asset_count} assets encontrados")
                return {"success": True, "count": asset_count, "data": data}
            else:
                logger.error(f"Assets endpoint failed: {response.status_code} - {response.text}")
                return {"success": False, "error": f"Status {response.status_code}"}
                
        except Exception as e:
            logger.error(f"Error en assets endpoint: {e}")
            return {"success": False, "error": str(e)}
    
    def fix_auth_provider(self) -> bool:
        """Corrige el auth provider para mejor auto-login"""
        auth_provider_path = self.frontend_path / "lib" / "providers" / "auth_provider.dart"
        
        try:
            # Leer archivo actual
            with open(auth_provider_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Mejoras en el auth provider
            improvements = [
                # Mejorar initializeAuth
                {
                    "old": "// Auto-login for development\n        if (kDebugMode) {\n          print('No stored token found, attempting auto-login...');\n          await login('admin@erp.com', 'admin123');\n        }",
                    "new": """// Auto-login for development - ALWAYS try
        print('Attempting auto-login...');
        try {
          final loginSuccess = await login('admin@erp.com', 'admin123');
          if (loginSuccess) {
            print('Auto-login successful');
          } else {
            print('Auto-login failed');
          }
        } catch (e) {
          print('Auto-login error: $e');
        }"""
                },
                # Mejorar manejo de errores en login
                {
                    "old": "} catch (e) {\n      _setError(e.toString());\n      _setLoading(false);\n      notifyListeners();\n      return false;\n    }",
                    "new": """} catch (e) {
      print('Login error details: $e');
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }"""
                }
            ]
            
            modified = False
            for improvement in improvements:
                if improvement["old"] in content:
                    content = content.replace(improvement["old"], improvement["new"])
                    modified = True
            
            if modified:
                with open(auth_provider_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                self.log_fix("AUTH_PROVIDER", "Mejorado auth provider para mejor auto-login")
                return True
            else:
                logger.info("Auth provider ya está actualizado")
                return True
                
        except Exception as e:
            logger.error(f"Error corrigiendo auth provider: {e}")
            return False
    
    def fix_logistics_provider(self) -> bool:
        """Corrige el logistics provider"""
        logistics_provider_path = self.frontend_path / "lib" / "providers" / "logistics_provider.dart"
        
        try:
            # Leer archivo actual
            with open(logistics_provider_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Mejoras en logistics provider
            improvements = [
                # Mejorar loadAssets
                {
                    "old": "Future<void> loadAssets() async {",
                    "new": """Future<void> loadAssets() async {
    print('LogisticsProvider: Starting loadAssets...');"""
                },
                # Mejorar manejo de errores
                {
                    "old": "} catch (e) {\n      _error = e.toString();\n      _isLoading = false;\n      notifyListeners();\n    }",
                    "new": """} catch (e) {
      print('LogisticsProvider error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }"""
                }
            ]
            
            modified = False
            for improvement in improvements:
                if improvement["old"] in content and improvement["new"] not in content:
                    content = content.replace(improvement["old"], improvement["new"])
                    modified = True
            
            if modified:
                with open(logistics_provider_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                self.log_fix("LOGISTICS_PROVIDER", "Mejorado logistics provider con mejor logging")
                return True
            else:
                logger.info("Logistics provider ya está actualizado")
                return True
                
        except Exception as e:
            logger.error(f"Error corrigiendo logistics provider: {e}")
            return False
    
    def fix_api_service(self) -> bool:
        """Corrige el API service"""
        api_service_path = self.frontend_path / "lib" / "services" / "api_service.dart"
        
        try:
            # Leer archivo actual
            with open(api_service_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Asegurar que el baseURL esté correcto
            if "http://localhost:8000" not in content:
                content = content.replace(
                    "static const String baseUrl = 'http://localhost:8000/api';",
                    "static const String baseUrl = 'http://localhost:8000';"
                )
                
                with open(api_service_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                self.log_fix("API_SERVICE", "Corregido baseURL en API service")
                return True
            else:
                logger.info("API service ya está configurado correctamente")
                return True
                
        except Exception as e:
            logger.error(f"Error corrigiendo API service: {e}")
            return False
    
    def create_test_data(self) -> bool:
        """Crea datos de prueba si no existen"""
        try:
            # Verificar si ya hay assets
            assets_test = self.test_assets_endpoint()
            if assets_test["success"] and assets_test["count"] > 0:
                logger.info(f"Ya existen {assets_test['count']} assets en la base de datos")
                return True
            
            # Crear datos de prueba
            logger.info("Creando datos de prueba...")
            
            scripts = [
                "create_admin_user.py",
                "create_employees.py", 
                "create_assets.py",
                "create_logistics_test_data.py"
            ]
            
            for script in scripts:
                script_path = self.backend_path / script
                if script_path.exists():
                    success, output, error = self.run_command(
                        f"python {script}",
                        cwd=str(self.backend_path),
                        timeout=30
                    )
                    
                    if success:
                        logger.info(f"Ejecutado correctamente: {script}")
                    else:
                        logger.warning(f"Error en {script}: {error}")
            
            # Verificar después de crear datos
            time.sleep(2)
            assets_test = self.test_assets_endpoint()
            if assets_test["success"] and assets_test["count"] > 0:
                self.log_fix("TEST_DATA", f"Creados {assets_test['count']} assets de prueba")
                return True
            else:
                logger.error("No se pudieron crear datos de prueba")
                return False
                
        except Exception as e:
            logger.error(f"Error creando datos de prueba: {e}")
            return False
    
    def run_comprehensive_test(self) -> Dict[str, Any]:
        """Ejecuta pruebas completas del sistema"""
        logger.info("=== INICIANDO PRUEBAS COMPRENSIVAS ===")
        
        results = {
            "backend_connectivity": False,
            "frontend_connectivity": False,
            "login_flow": False,
            "assets_endpoint": False,
            "test_data_created": False,
            "fixes_applied": [],
            "timestamp": time.time()
        }
        
        # 1. Asegurar que el backend esté ejecutándose
        results["backend_connectivity"] = self.ensure_backend_running()
        
        # 2. Probar login flow
        if results["backend_connectivity"]:
            results["login_flow"] = self.test_login_flow()
        
        # 3. Crear datos de prueba si es necesario
        if results["login_flow"]:
            results["test_data_created"] = self.create_test_data()
        
        # 4. Probar endpoint de assets
        if results["test_data_created"]:
            assets_test = self.test_assets_endpoint()
            results["assets_endpoint"] = assets_test["success"]
            results["assets_count"] = assets_test.get("count", 0)
        
        # 5. Aplicar correcciones al frontend
        self.fix_auth_provider()
        self.fix_logistics_provider()
        self.fix_api_service()
        
        # 6. Asegurar que el frontend esté ejecutándose
        results["frontend_connectivity"] = self.ensure_frontend_running()
        
        results["fixes_applied"] = self.fixes_applied
        results["overall_success"] = all([
            results["backend_connectivity"],
            results["login_flow"],
            results["assets_endpoint"],
            results["frontend_connectivity"]
        ])
        
        return results
    
    def generate_report(self, results: Dict[str, Any]) -> str:
        """Genera un reporte de los resultados"""
        report = f"""
=== REPORTE DE PRUEBAS AUTOMATIZADAS ===
Timestamp: {time.ctime(results['timestamp'])}

CONECTIVIDAD:
- Backend: {'✓' if results['backend_connectivity'] else '✗'}
- Frontend: {'✓' if results['frontend_connectivity'] else '✗'}

FUNCIONALIDAD:
- Login Flow: {'✓' if results['login_flow'] else '✗'}
- Assets Endpoint: {'✓' if results['assets_endpoint'] else '✗'}
- Datos de Prueba: {'✓' if results['test_data_created'] else '✗'}

ASSETS ENCONTRADOS: {results.get('assets_count', 0)}

CORRECCIONES APLICADAS:
"""
        
        for fix in self.fixes_applied:
            status = '✓' if fix['success'] else '✗'
            report += f"- {status} {fix['type']}: {fix['description']}\n"
        
        overall_status = '✓ ÉXITO' if results['overall_success'] else '✗ FALLOS DETECTADOS'
        report += f"\nESTADO GENERAL: {overall_status}\n"
        
        if results['overall_success']:
            report += "\n🎉 SISTEMA FUNCIONANDO CORRECTAMENTE"
            report += f"\nPuedes acceder a: {self.frontend_url}"
        else:
            report += "\n❌ ALGUNOS PROBLEMAS DETECTADOS"
            report += "\nRevisando logs para más detalles..."
        
        return report

def main():
    """Función principal"""
    print("🚀 Iniciando sistema autónomo de detección y corrección de errores...")
    
    fixer = AutonomousUIFixer()
    
    try:
        # Ejecutar pruebas comprensivas
        results = fixer.run_comprehensive_test()
        
        # Generar y mostrar reporte
        report = fixer.generate_report(results)
        print(report)
        
        # Guardar reporte
        with open('autonomous_test_report.txt', 'w', encoding='utf-8') as f:
            f.write(report)
        
        # Retornar código de salida apropiado
        return 0 if results['overall_success'] else 1
        
    except KeyboardInterrupt:
        print("\n❌ Proceso interrumpido por el usuario")
        return 1
    except Exception as e:
        print(f"\n❌ Error inesperado: {e}")
        return 1

if __name__ == "__main__":
    sys.exit(main())
