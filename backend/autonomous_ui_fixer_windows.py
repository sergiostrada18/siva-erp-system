#!/usr/bin/env python3
"""
Sistema autónomo de detección y corrección de errores de UI (versión Windows)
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

# Configurar logging para Windows
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('autonomous_fixer.log', encoding='utf-8'),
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
        status = "SUCCESS" if success else "FAILED"
        logger.info(f"[{status}] {fix_type}: {description}")
        
    def run_command(self, command: str, cwd: str = None, timeout: int = 30) -> tuple:
        """Ejecuta un comando y retorna (success, output, error)"""
        try:
            result = subprocess.run(
                command,
                shell=True,
                capture_output=True,
                text=True,
                timeout=timeout,
                cwd=cwd,
                encoding='utf-8'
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
    
    def check_backend_running(self) -> bool:
        """Verifica que el backend esté ejecutándose"""
        if self.test_backend_connectivity():
            logger.info("Backend is running correctly")
            return True
        else:
            logger.error("Backend is not running!")
            logger.info("Please start backend with: cd backend && python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000")
            return False
    
    def check_frontend_running(self) -> bool:
        """Verifica que el frontend esté ejecutándose"""
        if self.test_frontend_connectivity():
            logger.info("Frontend is running correctly")
            return True
        else:
            logger.error("Frontend is not running!")
            logger.info("Please start frontend with: cd frontend && flutter run -d chrome --web-port=3000")
            return False
    
    def test_login_flow(self) -> bool:
        """Prueba el flujo de login"""
        try:
            # Probar login directo
            response = requests.post(
                f"{self.backend_url}/api/v1/auth/login",
                data={"username": "admin@erp.com", "password": "admin123"},
                headers={"Content-Type": "application/x-www-form-urlencoded"},
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                if "access_token" in data:
                    logger.info("Login flow works correctly")
                    return True
            
            logger.error(f"Login failed: {response.status_code} - {response.text}")
            return False
            
        except Exception as e:
            logger.error(f"Error in login flow: {e}")
            return False
    
    def test_logistics_ui_flow(self) -> Dict[str, Any]:
        """Prueba el flujo completo de la UI de logística"""
        try:
            # Obtener token
            login_response = requests.post(
                f"{self.backend_url}/api/v1/auth/login",
                data={"username": "admin@erp.com", "password": "admin123"},
                headers={"Content-Type": "application/x-www-form-urlencoded"},
                timeout=10
            )
            
            if login_response.status_code != 200:
                return {"success": False, "error": "Login failed", "details": login_response.text}
            
            token = login_response.json()["access_token"]
            headers = {"Authorization": f"Bearer {token}"}
            
            # Probar todos los endpoints de logística
            endpoints = {
                "assets": "/api/v1/logistics/assets/",
                "stats": "/api/v1/logistics/stats/",
                "maintenance": "/api/v1/logistics/maintenance/",
                "fuel": "/api/v1/logistics/fuel/",
                "alerts": "/api/v1/logistics/alerts/"
            }
            
            results = {}
            for name, endpoint in endpoints.items():
                try:
                    response = requests.get(f"{self.backend_url}{endpoint}", headers=headers, timeout=10)
                    if response.status_code == 200:
                        data = response.json()
                        count = len(data) if isinstance(data, list) else "N/A"
                        results[name] = {"success": True, "count": count}
                        logger.info(f"✓ {name}: {count} items")
                    else:
                        results[name] = {"success": False, "error": f"Status {response.status_code}"}
                        logger.error(f"✗ {name}: Error {response.status_code}")
                except Exception as e:
                    results[name] = {"success": False, "error": str(e)}
                    logger.error(f"✗ {name}: {e}")
            
            return {"success": True, "endpoints": results}
            
        except Exception as e:
            logger.error(f"Error in logistics UI flow test: {e}")
            return {"success": False, "error": str(e)}
    
    def create_test_data(self) -> bool:
        """Crea datos de prueba si no existen"""
        try:
            # Verificar si ya hay assets
            logistics_test = self.test_logistics_ui_flow()
            if logistics_test["success"] and logistics_test["endpoints"]["assets"]["success"]:
                count = logistics_test["endpoints"]["assets"]["count"]
                if count > 0:
                    logger.info(f"Already have {count} assets in database")
                    return True
            
            # Crear datos de prueba
            logger.info("Creating test data...")
            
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
                        logger.info(f"Successfully executed: {script}")
                    else:
                        logger.warning(f"Error in {script}: {error}")
            
            # Verificar después de crear datos
            time.sleep(2)
            logistics_test = self.test_logistics_ui_flow()
            if logistics_test["success"] and logistics_test["endpoints"]["assets"]["success"]:
                count = logistics_test["endpoints"]["assets"]["count"]
                if count > 0:
                    self.log_fix("TEST_DATA", f"Created {count} test assets")
                    return True
            
            logger.error("Could not create test data")
            return False
                
        except Exception as e:
            logger.error(f"Error creating test data: {e}")
            return False
    
    def run_comprehensive_test(self) -> Dict[str, Any]:
        """Ejecuta pruebas completas del sistema"""
        logger.info("=== STARTING COMPREHENSIVE TESTS ===")
        
        results = {
            "backend_connectivity": False,
            "frontend_connectivity": False,
            "login_flow": False,
            "logistics_endpoints": False,
            "test_data_exists": False,
            "automatic_fixes_applied": False,
            "frontend_auth_state": {},
            "fixes_applied": [],
            "timestamp": time.time(),
            "servers_status": {}
        }
        
        # 1. Verificar que el backend esté ejecutándose
        results["backend_connectivity"] = self.check_backend_running()
        if not results["backend_connectivity"]:
            results["servers_status"]["backend"] = "NOT_RUNNING"
            return results
        
        # 2. Verificar que el frontend esté ejecutándose  
        results["frontend_connectivity"] = self.check_frontend_running()
        if not results["frontend_connectivity"]:
            results["servers_status"]["frontend"] = "NOT_RUNNING"
            # Continuar las pruebas aunque el frontend no esté corriendo
        
        # 3. Aplicar correcciones automáticas
        results["automatic_fixes_applied"] = self.apply_automatic_fixes()
        
        # 4. Verificar estado de autenticación del frontend
        auth_state = self.check_frontend_auth_state()
        results["frontend_auth_state"] = auth_state
        
        # 5. Probar login flow
        results["login_flow"] = self.test_login_flow()
        
        # 6. Crear datos de prueba si es necesario
        if results["login_flow"]:
            results["test_data_exists"] = self.create_test_data()
        
        # 7. Probar todos los endpoints de logística
        if results["test_data_exists"]:
            logistics_test = self.test_logistics_ui_flow()
            results["logistics_endpoints"] = logistics_test["success"]
            if logistics_test["success"]:
                results["logistics_data"] = logistics_test["endpoints"]
        
        results["fixes_applied"] = self.fixes_applied
        results["overall_success"] = all([
            results["backend_connectivity"],
            results["login_flow"],
            results["logistics_endpoints"]
        ])
        
        return results
    
    def generate_report(self, results: Dict[str, Any]) -> str:
        """Genera un reporte de los resultados"""
        report = f"""
=== AUTOMATED TESTS REPORT ===
Timestamp: {time.ctime(results['timestamp'])}

SERVER STATUS:
- Backend: {'RUNNING' if results['backend_connectivity'] else 'NOT RUNNING'}
- Frontend: {'RUNNING' if results['frontend_connectivity'] else 'NOT RUNNING'}

FUNCTIONALITY TESTS:
- Login Flow: {'PASS' if results['login_flow'] else 'FAIL'}
- Test Data: {'EXISTS' if results['test_data_exists'] else 'MISSING'}
- Logistics Endpoints: {'PASS' if results['logistics_endpoints'] else 'FAIL'}

LOGISTICS DATA:
"""
        
        if 'logistics_data' in results:
            for endpoint, data in results['logistics_data'].items():
                status = 'PASS' if data['success'] else 'FAIL'
                count = data.get('count', 'N/A')
                report += f"- {endpoint}: {status} ({count} items)\n"
        
        report += "\nFIXES APPLIED:\n"
        for fix in self.fixes_applied:
            status = 'SUCCESS' if fix['success'] else 'FAILED'
            report += f"- [{status}] {fix['type']}: {fix['description']}\n"
        
        overall_status = 'SUCCESS' if results['overall_success'] else 'ISSUES DETECTED'
        report += f"\nOVERALL STATUS: {overall_status}\n"
        
        if not results['backend_connectivity']:
            report += "\n[REQUIRED] Start backend with:"
            report += "\n  cd backend && python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"
        
        if not results['frontend_connectivity']:
            report += "\n[REQUIRED] Start frontend with:"
            report += "\n  cd frontend && flutter run -d chrome --web-port=3000"
        
        if results['overall_success']:
            report += f"\n[SUCCESS] LOGISTICS MODULE WORKING"
            report += f"\nAccess: {self.frontend_url}/#/logistics"
        else:
            report += "\n[ERROR] PROBLEMS DETECTED - Check details above"
        
        return report

    def apply_automatic_fixes(self) -> bool:
        """Aplica correcciones automáticas comunes"""
        logger.info("=== APPLYING AUTOMATIC FIXES ===")
        
        fixes_applied = 0
        
        # Fix 1: Verificar y actualizar auto-login en auth_provider.dart
        auth_provider_path = self.frontend_path / "lib" / "providers" / "auth_provider.dart"
        if auth_provider_path.exists():
            try:
                content = auth_provider_path.read_text(encoding='utf-8')
                if "await login('admin@erp.com', 'admin123');" not in content:
                    # Aplicar fix de auto-login
                    updated_content = content.replace(
                        "} else {\n        // Auto-login for development",
                        """} else {
        // Auto-login for development
        if (kDebugMode) {
          print('No stored token found, attempting auto-login...');
          await login('admin@erp.com', 'admin123');
        }"""
                    )
                    if updated_content != content:
                        auth_provider_path.write_text(updated_content, encoding='utf-8')
                        self.log_fix("AUTO_LOGIN", "Added auto-login to auth_provider.dart")
                        fixes_applied += 1
            except Exception as e:
                logger.error(f"Error fixing auth_provider.dart: {e}")
        
        # Fix 2: Regenerar archivos .g.dart si es necesario
        try:
            success, output, error = self.run_command(
                "flutter packages pub run build_runner build --delete-conflicting-outputs",
                cwd=str(self.frontend_path),
                timeout=60
            )
            if success:
                self.log_fix("BUILD_RUNNER", "Regenerated .g.dart files")
                fixes_applied += 1
            else:
                logger.warning(f"build_runner warning: {error}")
        except Exception as e:
            logger.error(f"Error running build_runner: {e}")
        
        # Fix 3: Limpiar y obtener dependencias del frontend
        try:
            success, _, _ = self.run_command("flutter clean", cwd=str(self.frontend_path), timeout=30)
            if success:
                success, _, _ = self.run_command("flutter pub get", cwd=str(self.frontend_path), timeout=30)
                if success:
                    self.log_fix("FLUTTER_DEPS", "Cleaned and updated Flutter dependencies")
                    fixes_applied += 1
        except Exception as e:
            logger.error(f"Error cleaning Flutter: {e}")
        
        logger.info(f"Applied {fixes_applied} automatic fixes")
        return fixes_applied > 0

    def check_frontend_auth_state(self) -> Dict[str, Any]:
        """Verifica el estado de autenticación del frontend"""
        try:
            # Verificar archivos de configuración
            auth_provider_path = self.frontend_path / "lib" / "providers" / "auth_provider.dart"
            
            if not auth_provider_path.exists():
                return {"success": False, "error": "auth_provider.dart not found"}
            
            content = auth_provider_path.read_text(encoding='utf-8')
            
            checks = {
                "auto_login_present": "await login('admin@erp.com', 'admin123');" in content,
                "debug_mode_check": "if (kDebugMode)" in content,
                "proper_imports": "import 'package:flutter/foundation.dart';" in content
            }
            
            logger.info(f"Auth state checks: {checks}")
            return {"success": True, "checks": checks}
            
        except Exception as e:
            logger.error(f"Error checking frontend auth state: {e}")
            return {"success": False, "error": str(e)}

    # ...existing code...
def main():
    """Función principal"""
    print("Starting autonomous error detection and correction system...")
    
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
        print("\nProcess interrupted by user")
        return 1
    except Exception as e:
        print(f"\nUnexpected error: {e}")
        return 1

if __name__ == "__main__":
    sys.exit(main())
