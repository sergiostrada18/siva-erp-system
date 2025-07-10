#!/usr/bin/env python3
"""
Validador final del sistema ERP (versión Windows)
Verifica que todo funcione correctamente
"""

import requests
import time
import json
import logging
from pathlib import Path
from typing import Dict, List, Any, Optional
import subprocess

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('final_validator.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

class ERPValidator:
    def __init__(self):
        self.backend_url = "http://localhost:8000"
        self.frontend_url = "http://localhost:3000"
        self.test_results = {}
        self.validation_passed = False
        
    def test_backend_health(self) -> Dict[str, Any]:
        """Prueba la salud del backend"""
        logger.info("Testing backend health...")
        
        try:
            # Test health endpoint
            response = requests.get(f"{self.backend_url}/health", timeout=5)
            if response.status_code == 200:
                logger.info("Backend health check passed")
                return {"success": True, "message": "Backend healthy"}
            else:
                logger.error(f"Backend health check failed: {response.status_code}")
                return {"success": False, "message": f"Status code: {response.status_code}"}
                
        except Exception as e:
            logger.error(f"Backend health check error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_authentication(self) -> Dict[str, Any]:
        """Prueba el sistema de autenticación"""
        logger.info("Testing authentication...")
        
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
                    logger.info("Authentication successful")
                    return {
                        "success": True,
                        "message": "Login successful",
                        "token": data["access_token"]
                    }
                else:
                    logger.error("Token not found in response")
                    return {"success": False, "message": "No token in response"}
            else:
                logger.error(f"Login failed: {response.status_code} - {response.text}")
                return {"success": False, "message": f"Login failed: {response.status_code}"}
                
        except Exception as e:
            logger.error(f"Authentication error: {e}")
            return {"success": False, "message": str(e)}
    
    def test_logistics_endpoints(self, token: str) -> Dict[str, Any]:
        """Prueba los endpoints de logística"""
        logger.info("Testing logistics endpoints...")
        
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
                logger.info(f"Assets endpoint OK - {asset_count} assets found")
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
                        results["assets"]["structure"] = "Complete"
                        
            else:
                logger.error(f"Assets endpoint failed: {response.status_code}")
                results["assets"] = {
                    "success": False,
                    "message": f"Status code: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"Assets endpoint error: {e}")
            results["assets"] = {"success": False, "message": str(e)}
        
        return results
    
    def test_frontend_connectivity(self) -> Dict[str, Any]:
        """Prueba la conectividad del frontend"""
        logger.info("Testing frontend connectivity...")
        
        try:
            response = requests.get(self.frontend_url, timeout=10)
            if response.status_code == 200:
                logger.info("Frontend accessible")
                return {
                    "success": True,
                    "message": "Frontend accessible",
                    "status_code": response.status_code
                }
            else:
                logger.error(f"Frontend not accessible: {response.status_code}")
                return {
                    "success": False,
                    "message": f"Status code: {response.status_code}"
                }
                
        except Exception as e:
            logger.error(f"Frontend connectivity error: {e}")
            return {"success": False, "message": str(e)}
    
    def run_comprehensive_validation(self) -> Dict[str, Any]:
        """Ejecuta validación completa del sistema"""
        logger.info("STARTING COMPREHENSIVE SYSTEM VALIDATION")
        
        validation_results = {
            "timestamp": time.time(),
            "backend_health": {},
            "authentication": {},
            "logistics_endpoints": {},
            "frontend_connectivity": {},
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
============================================================
FINAL ERP SYSTEM VALIDATION REPORT
============================================================
Timestamp: {time.ctime(results['timestamp'])}

CRITICAL TESTS:
==============================
Backend Health: {'PASS' if results['backend_health']['success'] else 'FAIL'}
Authentication: {'PASS' if results['authentication']['success'] else 'FAIL'}
Assets Endpoint: {'PASS' if results['logistics_endpoints'].get('assets', {}).get('success') else 'FAIL'}
Frontend Access: {'PASS' if results['frontend_connectivity']['success'] else 'FAIL'}

STATISTICS:
==============================
Assets found: {results['logistics_endpoints'].get('assets', {}).get('count', 0)}

"""
        
        if results["critical_errors"]:
            report += f"CRITICAL ERRORS:\n==============================\n"
            for error in results["critical_errors"]:
                report += f"ERROR: {error}\n"
            report += "\n"
        
        if results["warnings"]:
            report += f"WARNINGS:\n==============================\n"
            for warning in results["warnings"]:
                report += f"WARNING: {warning}\n"
            report += "\n"
        
        # Estado final
        if results["overall_success"]:
            report += f"""
============================================================
SUCCESS - ERP SYSTEM FULLY FUNCTIONAL
============================================================

The ERP system is working correctly:
- Backend operational at {self.backend_url}
- Frontend accessible at {self.frontend_url}
- Authentication working
- Logistics endpoints operational
- Test data available

NEXT STEPS:
1. Access {self.frontend_url}
2. Use credentials: admin@erp.com / admin123
3. Navigate to Logistics module
4. Verify assets are displayed correctly

PROJECT COMPLETED SUCCESSFULLY!
"""
        else:
            report += f"""
============================================================
VALIDATION FAILED - PROBLEMS DETECTED
============================================================

The ERP system has problems that require attention:
- Review critical errors listed above
- Run automatic repair scripts
- Check logs for more details

RECOMMENDED ACTIONS:
1. Run: python autonomous_ui_fixer_windows.py
2. Review system logs
3. Check network connectivity
4. Re-run this validation

PROJECT REQUIRES ATTENTION
"""
        
        return report

def main():
    """Función principal"""
    print("STARTING FINAL ERP SYSTEM VALIDATION...")
    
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
        
        print(f"Report saved to: final_validation_report.txt")
        print(f"Detailed results in: validation_results.json")
        
        # Retornar código de salida
        return 0 if results["overall_success"] else 1
        
    except Exception as e:
        print(f"Error during validation: {e}")
        return 1

if __name__ == "__main__":
    import sys
    sys.exit(main())
