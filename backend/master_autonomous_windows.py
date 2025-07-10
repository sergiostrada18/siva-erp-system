#!/usr/bin/env python3
"""
SCRIPT MAESTRO AUTÓNOMO (versión Windows)
Ejecuta todo el proceso de corrección y validación sin intervención del usuario
"""

import os
import sys
import time
import subprocess
import logging
from pathlib import Path

# Configurar logging para Windows
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('master_autonomous.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

def run_script(script_name: str, timeout: int = 300) -> tuple:
    """Ejecuta un script y retorna (success, output, error)"""
    logger.info(f"Executing {script_name}...")
    
    try:
        result = subprocess.run(
            [sys.executable, script_name],
            capture_output=True,
            text=True,
            timeout=timeout,
            cwd="c:/Users/sergio/fastapi-erp/backend",
            encoding='utf-8'
        )
        
        success = result.returncode == 0
        logger.info(f"{'SUCCESS' if success else 'FAILED'} {script_name} completed")
        
        return success, result.stdout, result.stderr
        
    except subprocess.TimeoutExpired:
        logger.error(f"TIMEOUT {script_name} timeout after {timeout} seconds")
        return False, "", f"Timeout after {timeout} seconds"
    except Exception as e:
        logger.error(f"ERROR executing {script_name}: {e}")
        return False, "", str(e)

def main():
    """Función principal del script maestro"""
    print("""
    ===============================================
    ERP MASTER AUTONOMOUS SYSTEM
    ===============================================
    
    AUTONOMOUS CORRECTION AND VALIDATION SYSTEM
    Will execute the entire process without user intervention
    """)
    
    start_time = time.time()
    
    # Verificar que estamos en el directorio correcto
    backend_path = Path("c:/Users/sergio/fastapi-erp/backend")
    if not backend_path.exists():
        logger.error("Backend directory not found")
        return 1
    
    # Cambiar al directorio backend
    os.chdir(str(backend_path))
    
    # Scripts a ejecutar en orden
    scripts = [
        {
            "name": "autonomous_ui_fixer_windows.py",
            "description": "Autonomous system correction",
            "timeout": 300,
            "critical": True
        },
        {
            "name": "final_validator_windows.py", 
            "description": "Final system validation",
            "timeout": 120,
            "critical": True
        }
    ]
    
    results = {}
    overall_success = True
    
    logger.info("STARTING MASTER AUTONOMOUS PROCESS")
    
    # Ejecutar scripts en secuencia
    for script_info in scripts:
        script_name = script_info["name"]
        timeout = script_info["timeout"]
        critical = script_info["critical"]
        
        logger.info(f"PHASE: {script_info['description']}")
        
        # Ejecutar script
        success, output, error = run_script(script_name, timeout)
        
        # Guardar resultados
        results[script_name] = {
            "success": success,
            "output": output,
            "error": error,
            "critical": critical
        }
        
        # Verificar si falló un script crítico
        if not success and critical:
            logger.error(f"CRITICAL FAILURE in {script_name}")
            overall_success = False
            
            # Mostrar error para debugging
            if error:
                logger.error(f"Error details: {error}")
            
            # Detener si es crítico
            logger.error("STOPPING process due to critical failure")
            break
        elif success:
            logger.info(f"SUCCESS {script_name} completed successfully")
        else:
            logger.warning(f"WARNING {script_name} failed but not critical")
    
    # Calcular tiempo total
    total_time = time.time() - start_time
    
    # Generar reporte final
    print("\n" + "="*80)
    print("FINAL MASTER PROCESS REPORT")
    print("="*80)
    print(f"Total execution time: {total_time:.2f} seconds")
    print(f"Timestamp: {time.ctime()}")
    print()
    
    # Mostrar resultados de cada script
    for script_name, result in results.items():
        status = "SUCCESS" if result["success"] else "FAILED"
        critical = " (CRITICAL)" if result["critical"] else ""
        print(f"{status} {script_name}{critical}")
    
    print()
    
    # Estado final
    if overall_success:
        print("SUCCESS MASTER PROCESS COMPLETED SUCCESSFULLY")
        print("="*80)
        print("The ERP system is fully functional:")
        print("- All corrections applied")
        print("- Final validation successful")
        print("- System ready to use")
        print()
        print("SYSTEM ACCESS:")
        print("- Frontend: http://localhost:3000")
        print("- Backend: http://localhost:8000")
        print("- User: admin@erp.com")
        print("- Password: admin123")
        print()
        print("NEXT STEPS:")
        print("1. Run: python erp_launcher.py")
        print("2. Open browser at http://localhost:3000")
        print("3. Use admin credentials")
        print("4. Navigate to Logistics module")
        print()
        print("PROJECT COMPLETED SUCCESSFULLY!")
        
    else:
        print("FAILED MASTER PROCESS FAILED")
        print("="*80)
        print("Critical problems detected:")
        
        for script_name, result in results.items():
            if not result["success"] and result["critical"]:
                print(f"ERROR {script_name}: {result['error']}")
        
        print()
        print("RECOMMENDED ACTIONS:")
        print("1. Review detailed logs in master_autonomous.log")
        print("2. Execute individual scripts for more details")
        print("3. Check network connectivity")
        print("4. Verify ports 8000 and 3000 are available")
        print("5. Re-run this master script")
        print()
        print("PROJECT REQUIRES ATTENTION")
    
    # Guardar reporte detallado
    report_path = "master_autonomous_report.txt"
    with open(report_path, "w", encoding="utf-8") as f:
        f.write(f"MASTER AUTONOMOUS REPORT\n")
        f.write(f"Timestamp: {time.ctime()}\n")
        f.write(f"Total time: {total_time:.2f} seconds\n")
        f.write(f"General success: {overall_success}\n\n")
        
        for script_name, result in results.items():
            f.write(f"=== {script_name} ===\n")
            f.write(f"Success: {result['success']}\n")
            f.write(f"Critical: {result['critical']}\n")
            f.write(f"Output:\n{result['output']}\n")
            f.write(f"Error:\n{result['error']}\n\n")
    
    logger.info(f"Detailed report saved to: {report_path}")
    
    # Retornar código de salida
    return 0 if overall_success else 1

if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        logger.info("Process interrupted by user")
        sys.exit(1)
    except Exception as e:
        logger.error(f"Unexpected error: {e}")
        sys.exit(1)
