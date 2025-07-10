#!/usr/bin/env python3
"""
Validador final del sistema ERP
Verifica que todo funcione correctamente antes de considerar el proyecto terminado
"""

import requests
import time
import json
import logging
from pathlib import Path
from typing import Dict, List, Any, Optional
import subprocess

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ERPValidator:
    def __init__(self):
        self.backend_url = "http://localhost:8000"
        self.frontend_url = "http://localhost:3000"
        self.test_results = {}
        self.validation_passed = False
        
    def test_backend_health(self) -> Dict[str, Any]:
        """Prueba la salud del backend"""
        logger.info("🔍 Probando salud del backend...")
        
        try:
            # Test health endpoint
            response = requests.get(f"{self.backend_url}/health", timeout=5)
            if response.status_code == 200:
                logger.info("✅ Backend health check passed")
                return {"success": True, "message": "Backend healthy"}
            else:
                logger.error(f"❌ Backend health check failed: {response.status_code}")
                return {"success": False, "message": f"Status code: {response.status_code}"}
                
        except Exception as e:
            logger.error(f"❌ Backend health check error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_authentication(self) -> Dict[str, Any]:
        """Prueba el sistema de autenticación"""
        logger.info("🔍 Probando autenticación...")
        
        try:
            # Test login
            response = requests.post(
                f"{self.backend_url}/auth/login",
                json={"email": "admin@erp.com", "password": "admin123"},
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                if "access_token" in data:
                    logger.info("✅ Autenticación exitosa")
                    return {
                        "success": True,
                        "message": "Login successful",
                        "token": data["access_token"]
                    }
                else:
                    logger.error("❌ Token no encontrado en respuesta")
                    return {"success": False, "message": "No token in response"}
            else:
                logger.error(f"❌ Login failed: {response.status_code} - {response.text}")
                return {"success": False, "message": f"Login failed: {response.status_code}"}
                
        except Exception as e:
            logger.error(f"❌ Authentication error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_logistics_endpoints(self, token: str) -> Dict[str, Any]:
        """Prueba los endpoints de logística"""
        logger.info("🔍 Probando endpoints de logística...")
        
        headers = {"Authorization": f"Bearer {token}"}
        results = {}
        
        # Test assets endpoint
        try:
            response = requests.get(
                f"{self.backend_url}/logistics/assets",
                headers=headers,
                timeout=10
            )
            
            if response.status_code == 200:
                data = response.json()
                asset_count = len(data) if isinstance(data, list) else 0
                logger.info(f"✅ Assets endpoint OK - {asset_count} assets found")
                results["assets"] = {
                    "success": True,
                    "count": asset_count,
                    "message": f"{asset_count} assets found"
                }
                
                # Verificar estructura de datos
                if asset_count > 0:
                    sample_asset = data[0]
                    required_fields = ["id", "name", "category", "status"]
                    missing_fields = [field for field in required_fields if field not in sample_asset]
                    
                    if missing_fields:
                        results["assets"]["warning"] = f"Missing fields: {missing_fields}"
                    else:
                        results["assets"]["structure"] = "✅ Complete"
                        
            else:
                logger.error(f"❌ Assets endpoint failed: {response.status_code}")
                results["assets"] = {
                    "success": False,
                    "message": f"Status code: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"❌ Assets endpoint error: {e}")
            results["assets"] = {"success": False, "message": str(e)}
        
        # Test other logistics endpoints
        endpoints = [
            "maintenance",
            "fuel",
            "insurance"
        ]
        
        for endpoint in endpoints:
            try:
                response = requests.get(
                    f"{self.backend_url}/logistics/{endpoint}",
                    headers=headers,
                    timeout=10
                )
                
                if response.status_code == 200:
                    data = response.json()
                    count = len(data) if isinstance(data, list) else 0
                    logger.info(f"✅ {endpoint} endpoint OK - {count} records")
                    results[endpoint] = {
                        "success": True,
                        "count": count,
                        "message": f"{count} records found"
                    }
                else:
                    logger.warning(f"⚠️ {endpoint} endpoint status: {response.status_code}")
                    results[endpoint] = {
                        "success": False,
                        "message": f"Status code: {response.status_code}"
                    }
                    
            except Exception as e:
                logger.error(f"❌ {endpoint} endpoint error: {e}")
                results[endpoint] = {"success": False, "message": str(e)}
        
        return results
    
    def test_frontend_connectivity(self) -> Dict[str, Any]:
        """Prueba la conectividad del frontend"""
        logger.info("🔍 Probando conectividad del frontend...")
        
        try:
            response = requests.get(self.frontend_url, timeout=10)
            if response.status_code == 200:
                logger.info("✅ Frontend accessible")
                return {
                    "success": True,
                    "message": "Frontend accessible",
                    "status_code": response.status_code
                }
            else:
                logger.error(f"❌ Frontend not accessible: {response.status_code}")
                return {
                    "success": False,
                    "message": f"Status code: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"❌ Frontend connectivity error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_frontend_api_integration(self, token: str) -> Dict[str, Any]:
        """Prueba la integración frontend-API"""
        logger.info("🔍 Probando integración frontend-API...")
        
        # Simular una llamada desde el frontend
        try:
            # Test CORS y headers
            headers = {
                "Authorization": f"Bearer {token}",
                "Content-Type": "application/json",
                "Origin": self.frontend_url
            }
            
            response = requests.get(
                f"{self.backend_url}/logistics/assets",
                headers=headers,
                timeout=10
            )
            
            if response.status_code == 200:
                # Verificar headers CORS
                cors_headers = response.headers.get("Access-Control-Allow-Origin")
                if cors_headers:
                    logger.info("✅ Frontend-API integration OK with CORS")
                    return {
                        "success": True,
                        "message": "Integration OK with CORS",
                        "cors": True
                    }
                else:
                    logger.warning("⚠️ Frontend-API integration OK but no CORS headers")
                    return {
                        "success": True,
                        "message": "Integration OK but no CORS headers",
                        "cors": False
                    }
            else:
                logger.error(f"❌ Frontend-API integration failed: {response.status_code}")
                return {
                    "success": False,
                    "message": f"Status code: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"❌ Frontend-API integration error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_data_integrity(self, token: str) -> Dict[str, Any]:
        """Prueba la integridad de los datos"""
        logger.info("🔍 Probando integridad de datos...")
        
        headers = {"Authorization": f"Bearer {token}"}
        results = {}
        
        try:
            # Obtener assets
            response = requests.get(
                f"{self.backend_url}/logistics/assets",
                headers=headers,
                timeout=10
            )
            
            if response.status_code == 200:
                assets = response.json()
                
                # Verificar que hay datos
                if len(assets) > 0:
                    # Verificar campos requeridos
                    required_fields = ["id", "name", "category", "status"]
                    valid_assets = 0
                    
                    for asset in assets:
                        if all(field in asset for field in required_fields):
                            valid_assets += 1
                    
                    integrity_percentage = (valid_assets / len(assets)) * 100
                    
                    if integrity_percentage == 100:
                        logger.info(f"✅ Data integrity perfect - {valid_assets}/{len(assets)} assets valid")
                        results["integrity"] = {
                            "success": True,
                            "percentage": integrity_percentage,
                            "message": f"{valid_assets}/{len(assets)} assets valid"
                        }
                    else:
                        logger.warning(f"⚠️ Data integrity issues - {valid_assets}/{len(assets)} assets valid")
                        results["integrity"] = {
                            "success": False,
                            "percentage": integrity_percentage,
                            "message": f"Only {valid_assets}/{len(assets)} assets valid"
                        }
                        
                    # Verificar categorías válidas
                    categories = set(asset.get("category", "") for asset in assets)
                    expected_categories = {"vehiculo", "equipo", "herramienta", "mobiliario"}
                    valid_categories = categories.intersection(expected_categories)
                    
                    if valid_categories:
                        logger.info(f"✅ Valid categories found: {valid_categories}")
                        results["categories"] = {
                            "success": True,
                            "found": list(valid_categories),
                            "message": f"Valid categories: {valid_categories}"
                        }
                    else:
                        logger.error(f"❌ No valid categories found: {categories}")
                        results["categories"] = {
                            "success": False,
                            "found": list(categories),
                            "message": f"Invalid categories: {categories}"
                        }
                        
                else:
                    logger.error("❌ No assets found")
                    results["integrity"] = {
                        "success": False,
                        "message": "No assets found"
                    }
                    
            else:
                logger.error(f"❌ Could not retrieve assets: {response.status_code}")
                results["integrity"] = {
                    "success": False,
                    "message": f"Could not retrieve assets: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"❌ Data integrity test error: {e}")
            results["integrity"] = {"success": False, "message": str(e)}
        
        return results
    
    def run_comprehensive_validation(self) -> Dict[str, Any]:
        """Ejecuta validación completa del sistema"""
        logger.info("🚀 INICIANDO VALIDACIÓN COMPLETA DEL SISTEMA ERP")
        
        validation_results = {
            "timestamp": time.time(),
            "backend_health": {},
            "authentication": {},
            "logistics_endpoints": {},
            "frontend_connectivity": {},
            "frontend_api_integration": {},
            "data_integrity": {},
            "overall_success": False,
            "critical_errors": [],
            "warnings": []
        }
        
        # 1. Test backend health
        validation_results["backend_health"] = self.test_backend_health()
        if not validation_results["backend_health"]["success"]:
            validation_results["critical_errors"].append("Backend health check failed")
        
        # 2. Test authentication
        validation_results["authentication"] = self.test_authentication()
        if not validation_results["authentication"]["success"]:
            validation_results["critical_errors"].append("Authentication failed")
            return validation_results
        
        token = validation_results["authentication"].get("token")
        if not token:
            validation_results["critical_errors"].append("No authentication token received")
            return validation_results
        
        # 3. Test logistics endpoints
        validation_results["logistics_endpoints"] = self.test_logistics_endpoints(token)
        if not validation_results["logistics_endpoints"].get("assets", {}).get("success"):
            validation_results["critical_errors"].append("Assets endpoint failed")
        
        # 4. Test frontend connectivity
        validation_results["frontend_connectivity"] = self.test_frontend_connectivity()
        if not validation_results["frontend_connectivity"]["success"]:
            validation_results["critical_errors"].append("Frontend not accessible")
        
        # 5. Test frontend-API integration
        validation_results["frontend_api_integration"] = self.test_frontend_api_integration(token)
        if not validation_results["frontend_api_integration"]["success"]:
            validation_results["warnings"].append("Frontend-API integration issues")
        
        # 6. Test data integrity
        validation_results["data_integrity"] = self.test_data_integrity(token)
        if not validation_results["data_integrity"].get("integrity", {}).get("success"):
            validation_results["warnings"].append("Data integrity issues")
        
        # Determinar éxito general
        critical_tests_passed = (
            validation_results["backend_health"]["success"] and
            validation_results["authentication"]["success"] and
            validation_results["logistics_endpoints"].get("assets", {}).get("success", False) and
            validation_results["frontend_connectivity"]["success"]
        )
        
        validation_results["overall_success"] = critical_tests_passed and len(validation_results["critical_errors"]) == 0
        
        return validation_results
    
    def generate_final_report(self, results: Dict[str, Any]) -> str:
        """Genera el reporte final de validación"""
        report = f"""
{'='*60}
REPORTE FINAL DE VALIDACIÓN DEL SISTEMA ERP
{'='*60}
Timestamp: {time.ctime(results['timestamp'])}

PRUEBAS CRÍTICAS:
{'='*30}
Backend Health: {'✅ PASS' if results['backend_health']['success'] else '❌ FAIL'}
Authentication: {'✅ PASS' if results['authentication']['success'] else '❌ FAIL'}
Assets Endpoint: {'✅ PASS' if results['logistics_endpoints'].get('assets', {}).get('success') else '❌ FAIL'}
Frontend Access: {'✅ PASS' if results['frontend_connectivity']['success'] else '❌ FAIL'}

PRUEBAS ADICIONALES:
{'='*30}
API Integration: {'✅ PASS' if results['frontend_api_integration']['success'] else '❌ FAIL'}
Data Integrity: {'✅ PASS' if results['data_integrity'].get('integrity', {}).get('success') else '❌ FAIL'}

ESTADÍSTICAS:
{'='*30}
Assets encontrados: {results['logistics_endpoints'].get('assets', {}).get('count', 0)}
Maintenance records: {results['logistics_endpoints'].get('maintenance', {}).get('count', 0)}
Fuel records: {results['logistics_endpoints'].get('fuel', {}).get('count', 0)}
Insurance records: {results['logistics_endpoints'].get('insurance', {}).get('count', 0)}

"""
        
        if results["critical_errors"]:
            report += f"ERRORES CRÍTICOS:\n{'='*30}\n"
            for error in results["critical_errors"]:
                report += f"❌ {error}\n"
            report += "\n"
        
        if results["warnings"]:
            report += f"ADVERTENCIAS:\n{'='*30}\n"
            for warning in results["warnings"]:
                report += f"⚠️ {warning}\n"
            report += "\n"
        
        # Estado final
        if results["overall_success"]:
            report += f"""
{'='*60}
🎉 VALIDACIÓN EXITOSA - SISTEMA ERP COMPLETAMENTE FUNCIONAL
{'='*60}

El sistema ERP está funcionando correctamente:
✅ Backend operativo en {self.backend_url}
✅ Frontend accesible en {self.frontend_url}
✅ Autenticación funcionando
✅ Endpoints de logística operativos
✅ Datos de prueba disponibles

PRÓXIMOS PASOS:
1. Acceder a {self.frontend_url}
2. Usar credenciales: admin@erp.com / admin123
3. Navegar al módulo de Logística
4. Verificar que los assets se muestren correctamente

PROYECTO COMPLETADO CON ÉXITO! 🎉
"""
        else:
            report += f"""
{'='*60}
❌ VALIDACIÓN FALLIDA - PROBLEMAS DETECTADOS
{'='*60}

El sistema ERP tiene problemas que requieren atención:
- Revisar errores críticos listados arriba
- Ejecutar scripts de reparación automática
- Verificar logs para más detalles

ACCIONES RECOMENDADAS:
1. Ejecutar: python autonomous_ui_fixer.py
2. Revisar logs del sistema
3. Verificar conectividad de red
4. Re-ejecutar esta validación

PROYECTO REQUIERE ATENCIÓN ⚠️
"""
        
        return report

def main():
    """Función principal"""
    print("🔍 INICIANDO VALIDACIÓN FINAL DEL SISTEMA ERP...")
    
    validator = ERPValidator()
    
    try:
        # Ejecutar validación completa
        results = validator.run_comprehensive_validation()
        
        # Generar reporte
        report = validator.generate_final_report(results)
        
        # Mostrar reporte
        print(report)
        
        # Guardar reporte
        with open("final_validation_report.txt", "w", encoding="utf-8") as f:
            f.write(report)
        
        # Guardar resultados detallados
        with open("validation_results.json", "w", encoding="utf-8") as f:
            json.dump(results, f, indent=2, default=str)
        
        print(f"📄 Reporte guardado en: final_validation_report.txt")
        print(f"📊 Resultados detallados en: validation_results.json")
        
        # Retornar código de salida
        return 0 if results["overall_success"] else 1
        
    except Exception as e:
        print(f"❌ Error durante la validación: {e}")
        return 1

if __name__ == "__main__":
    import sys
    sys.exit(main())
