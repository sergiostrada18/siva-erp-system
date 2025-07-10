"""
📋 REF: COPILOT_INTEGRATION_SUCCESS.md - ERP System Validation Script
⚠️  CRÍTICO: Script de validación completa del sistema ERP
"""
import requests
import json
import sys
from datetime import datetime

class ERPSystemValidator:
    """Validador completo del sistema ERP"""
    
    def __init__(self, base_url="http://localhost:8000"):
        self.base_url = base_url
        self.token = None
        self.session = requests.Session()
        
    def print_header(self, title):
        """Imprime un encabezado formateado"""
        print(f"\n{'='*60}")
        print(f"🔍 {title}")
        print(f"{'='*60}")
        
    def print_result(self, test_name, success, details=None):
        """Imprime el resultado de un test"""
        status = "✅ EXITOSO" if success else "❌ FALLIDO"
        print(f"{status} {test_name}")
        if details:
            print(f"   📋 Detalles: {details}")
            
    def test_backend_connectivity(self):
        """Prueba conectividad básica con el backend"""
        self.print_header("CONECTIVIDAD BACKEND")
        
        try:
            # Test de health check
            response = self.session.get(f"{self.base_url}/health", timeout=5)
            if response.status_code == 200:
                self.print_result("Health Check", True, "Backend respondiendo correctamente")
            else:
                self.print_result("Health Check", False, f"Status: {response.status_code}")
                
            # Test de documentación
            response = self.session.get(f"{self.base_url}/docs", timeout=5)
            if response.status_code == 200:
                self.print_result("Documentación API", True, "Swagger UI disponible")
            else:
                self.print_result("Documentación API", False, f"Status: {response.status_code}")
                
        except requests.RequestException as e:
            self.print_result("Conectividad Backend", False, f"Error: {e}")
            return False
            
        return True
        
    def test_authentication(self):
        """Prueba el sistema de autenticación"""
        self.print_header("AUTENTICACIÓN")
        
        try:
            # Test de login
            login_data = {
                "username": "admin",
                "password": "admin123"
            }
            
            response = self.session.post(
                f"{self.base_url}/api/v1/auth/login",
                data=login_data,
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                self.token = data.get("access_token")
                self.session.headers.update({"Authorization": f"Bearer {self.token}"})
                self.print_result("Login", True, "Token obtenido correctamente")
                return True
            else:
                self.print_result("Login", False, f"Status: {response.status_code}")
                return False
                
        except requests.RequestException as e:
            self.print_result("Login", False, f"Error: {e}")
            return False
            
    def test_logistics_module(self):
        """Prueba el módulo de logística"""
        self.print_header("MÓDULO DE LOGÍSTICA")
        
        endpoints = [
            ("/api/v1/logistics/assets", "Lista de activos"),
            ("/api/v1/logistics/dashboard", "Dashboard de logística"),
            ("/api/v1/logistics/maintenance", "Registros de mantenimiento"),
            ("/api/v1/logistics/fuel", "Registros de combustible")
        ]
        
        results = []
        
        for endpoint, description in endpoints:
            try:
                response = self.session.get(f"{self.base_url}{endpoint}", timeout=10)
                
                if response.status_code == 200:
                    data = response.json()
                    count = len(data) if isinstance(data, list) else 1
                    self.print_result(description, True, f"Datos disponibles: {count}")
                    results.append(True)
                else:
                    self.print_result(description, False, f"Status: {response.status_code}")
                    results.append(False)
                    
            except requests.RequestException as e:
                self.print_result(description, False, f"Error: {e}")
                results.append(False)
                
        return all(results)
        
    def test_it_module(self):
        """Prueba el módulo de IT"""
        self.print_header("MÓDULO DE IT")
        
        endpoints = [
            ("/api/v1/it/assets", "Activos IT"),
            ("/api/v1/it/consumables", "Consumibles IT"),
            ("/api/v1/it/tickets", "Tickets IT"),
            ("/api/v1/it/dashboard", "Dashboard IT")
        ]
        
        results = []
        
        for endpoint, description in endpoints:
            try:
                response = self.session.get(f"{self.base_url}{endpoint}", timeout=10)
                
                if response.status_code == 200:
                    data = response.json()
                    count = len(data) if isinstance(data, list) else 1
                    self.print_result(description, True, f"Datos disponibles: {count}")
                    results.append(True)
                else:
                    self.print_result(description, False, f"Status: {response.status_code}")
                    results.append(False)
                    
            except requests.RequestException as e:
                self.print_result(description, False, f"Error: {e}")
                results.append(False)
                
        return all(results)
        
    def test_hr_module(self):
        """Prueba el módulo de HR"""
        self.print_header("MÓDULO DE HR")
        
        endpoints = [
            ("/api/v1/hr/employees", "Empleados"),
            ("/api/v1/hr/dashboard", "Dashboard HR")
        ]
        
        results = []
        
        for endpoint, description in endpoints:
            try:
                response = self.session.get(f"{self.base_url}{endpoint}", timeout=10)
                
                if response.status_code == 200:
                    data = response.json()
                    count = len(data) if isinstance(data, list) else 1
                    self.print_result(description, True, f"Datos disponibles: {count}")
                    results.append(True)
                else:
                    self.print_result(description, False, f"Status: {response.status_code}")
                    results.append(False)
                    
            except requests.RequestException as e:
                self.print_result(description, False, f"Error: {e}")
                results.append(False)
                
        return all(results)
        
    def test_frontend_connectivity(self):
        """Prueba conectividad con el frontend"""
        self.print_header("CONECTIVIDAD FRONTEND")
        
        try:
            # Test de frontend Flutter
            response = requests.get("http://localhost:3000", timeout=5)
            if response.status_code == 200:
                self.print_result("Frontend Flutter", True, "Aplicación accesible")
                return True
            else:
                self.print_result("Frontend Flutter", False, f"Status: {response.status_code}")
                return False
                
        except requests.RequestException as e:
            self.print_result("Frontend Flutter", False, f"Error: {e}")
            return False
            
    def run_complete_validation(self):
        """Ejecuta validación completa del sistema"""
        print("="*80)
        print("🔍 VALIDACIÓN COMPLETA DEL SISTEMA ERP")
        print("="*80)
        print(f"📅 Ejecutado: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"🌐 URL Base: {self.base_url}")
        print("="*80)
        
        # Ejecutar todas las pruebas
        tests = [
            ("Conectividad Backend", self.test_backend_connectivity),
            ("Autenticación", self.test_authentication),
            ("Módulo Logística", self.test_logistics_module),
            ("Módulo IT", self.test_it_module),
            ("Módulo HR", self.test_hr_module),
            ("Conectividad Frontend", self.test_frontend_connectivity)
        ]
        
        results = []
        
        for test_name, test_func in tests:
            try:
                result = test_func()
                results.append({"test": test_name, "success": result})
            except Exception as e:
                self.print_result(test_name, False, f"Excepción: {e}")
                results.append({"test": test_name, "success": False})
                
        # Mostrar resumen
        self.print_summary(results)
        
    def print_summary(self, results):
        """Imprime resumen de la validación"""
        print("\n" + "="*80)
        print("📊 RESUMEN DE VALIDACIÓN")
        print("="*80)
        
        passed = sum(1 for r in results if r["success"])
        failed = len(results) - passed
        success_rate = (passed / len(results)) * 100
        
        print(f"📈 Total de pruebas: {len(results)}")
        print(f"✅ Exitosas: {passed}")
        print(f"❌ Fallidas: {failed}")
        print(f"📊 Tasa de éxito: {success_rate:.1f}%")
        
        print("\n📋 Detalle por módulo:")
        for result in results:
            status = "✅ EXITOSO" if result["success"] else "❌ FALLIDO"
            print(f"   {result['test']}: {status}")
            
        print("\n" + "="*80)
        
        if failed == 0:
            print("🎉 ¡VALIDACIÓN COMPLETA EXITOSA!")
            print("   El sistema ERP está funcionando correctamente")
            print("   Todos los módulos están operativos")
        elif success_rate >= 70:
            print("⚠️  VALIDACIÓN PARCIAL")
            print("   La mayoría de módulos están funcionando")
            print("   Revisar módulos fallidos")
        else:
            print("❌ VALIDACIÓN FALLIDA")
            print("   Múltiples módulos presentan problemas")
            print("   Revisar configuración del sistema")
            
        print("="*80)
        
        # Mostrar recomendaciones
        print("\n🔧 RECOMENDACIONES:")
        
        if any(not r["success"] for r in results if "Backend" in r["test"]):
            print("- Verificar que el backend esté corriendo en puerto 8000")
            print("- Ejecutar: uvicorn app.main:app --reload")
            
        if any(not r["success"] for r in results if "Frontend" in r["test"]):
            print("- Verificar que el frontend esté corriendo en puerto 3000")
            print("- Ejecutar: flutter run -d chrome --web-port=3000")
            
        if any(not r["success"] for r in results if "Autenticación" in r["test"]):
            print("- Verificar credenciales de admin (admin/admin123)")
            print("- Revisar configuración de JWT en el backend")
            
        if any(not r["success"] for r in results if "Módulo" in r["test"]):
            print("- Ejecutar scripts de generación de datos de prueba")
            print("- Verificar que la base de datos MongoDB esté corriendo")

def main():
    """Función principal"""
    validator = ERPSystemValidator()
    validator.run_complete_validation()

if __name__ == "__main__":
    main()
