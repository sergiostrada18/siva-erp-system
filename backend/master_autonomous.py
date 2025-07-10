#!/usr/bin/env python3
"""
SCRIPT MAESTRO AUTÓNOMO
Ejecuta todo el proceso de corrección y validación sin intervención del usuario
"""

import os
import sys
import time
import subprocess
import logging
from pathlib import Path

# Configurar logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('master_autonomous.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

def run_script(script_name: str, timeout: int = 300) -> tuple:
    """Ejecuta un script y retorna (success, output, error)"""
    logger.info(f"🚀 Ejecutando {script_name}...")
    
    try:
        result = subprocess.run(
            [sys.executable, script_name],
            capture_output=True,
            text=True,
            timeout=timeout,
            cwd="c:/Users/sergio/fastapi-erp/backend"
        )
        
        success = result.returncode == 0
        logger.info(f"{'✅' if success else '❌'} {script_name} completado")
        
        return success, result.stdout, result.stderr
        
    except subprocess.TimeoutExpired:
        logger.error(f"⏰ {script_name} timeout after {timeout} seconds")
        return False, "", f"Timeout after {timeout} seconds"
    except Exception as e:
        logger.error(f"❌ Error ejecutando {script_name}: {e}")
        return False, "", str(e)

def main():
    """Función principal del script maestro"""
    print("""
    ███████╗██████╗ ██████╗     ███╗   ███╗ █████╗ ███████╗████████╗███████╗██████╗ 
    ██╔════╝██╔══██╗██╔══██╗    ████╗ ████║██╔══██╗██╔════╝╚══██╔══╝██╔════╝██╔══██╗
    █████╗  ██████╔╝██████╔╝    ██╔████╔██║███████║███████╗   ██║   █████╗  ██████╔╝
    ██╔══╝  ██╔══██╗██╔═══╝     ██║╚██╔╝██║██╔══██║╚════██║   ██║   ██╔══╝  ██╔══██╗
    ███████╗██║  ██║██║         ██║ ╚═╝ ██║██║  ██║███████║   ██║   ███████╗██║  ██║
    ╚══════╝╚═╝  ╚═╝╚═╝         ╚═╝     ╚═╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚══════╝╚═╝  ╚═╝
    
    SISTEMA AUTÓNOMO DE CORRECCIÓN Y VALIDACIÓN
    Ejecutará todo el proceso sin intervención del usuario
    """)
    
    start_time = time.time()
    
    # Verificar que estamos en el directorio correcto
    backend_path = Path("c:/Users/sergio/fastapi-erp/backend")
    if not backend_path.exists():
        logger.error("❌ Directorio backend no encontrado")
        return 1
    
    # Cambiar al directorio backend
    os.chdir(str(backend_path))
    
    # Scripts a ejecutar en orden
    scripts = [
        {
            "name": "autonomous_ui_fixer.py",
            "description": "Corrección autónoma del sistema",
            "timeout": 300,
            "critical": True
        },
        {
            "name": "final_validator.py", 
            "description": "Validación final del sistema",
            "timeout": 120,
            "critical": True
        }
    ]
    
    results = {}
    overall_success = True
    
    logger.info("🏁 INICIANDO PROCESO MAESTRO AUTÓNOMO")
    
    # Ejecutar scripts en secuencia
    for script_info in scripts:
        script_name = script_info["name"]
        timeout = script_info["timeout"]
        critical = script_info["critical"]
        
        logger.info(f"📋 {script_info['description']}")
        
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
            logger.error(f"❌ FALLO CRÍTICO en {script_name}")
            overall_success = False
            
            # Mostrar error para debugging
            if error:
                logger.error(f"Error details: {error}")
            
            # Detener si es crítico
            logger.error("🛑 Deteniendo proceso debido a fallo crítico")
            break
        elif success:
            logger.info(f"✅ {script_name} completado exitosamente")
        else:
            logger.warning(f"⚠️ {script_name} falló pero no es crítico")
    
    # Calcular tiempo total
    total_time = time.time() - start_time
    
    # Generar reporte final
    print("\n" + "="*80)
    print("REPORTE FINAL DEL PROCESO MAESTRO")
    print("="*80)
    print(f"Tiempo total de ejecución: {total_time:.2f} segundos")
    print(f"Timestamp: {time.ctime()}")
    print()
    
    # Mostrar resultados de cada script
    for script_name, result in results.items():
        status = "✅ ÉXITO" if result["success"] else "❌ FALLO"
        critical = " (CRÍTICO)" if result["critical"] else ""
        print(f"{status} {script_name}{critical}")
    
    print()
    
    # Estado final
    if overall_success:
        print("🎉 PROCESO MAESTRO COMPLETADO CON ÉXITO")
        print("="*80)
        print("El sistema ERP está completamente funcional:")
        print("✅ Todas las correcciones aplicadas")
        print("✅ Validación final exitosa")
        print("✅ Sistema listo para usar")
        print()
        print("ACCESO AL SISTEMA:")
        print("🌐 Frontend: http://localhost:3000")
        print("🔧 Backend: http://localhost:8000")
        print("👤 Usuario: admin@erp.com")
        print("🔐 Contraseña: admin123")
        print()
        print("PRÓXIMOS PASOS:")
        print("1. Ejecutar: python erp_launcher.py")
        print("2. Abrir navegador en http://localhost:3000")
        print("3. Usar las credenciales de admin")
        print("4. Navegar al módulo de Logística")
        print()
        print("¡PROYECTO COMPLETADO EXITOSAMENTE! 🎉")
        
    else:
        print("❌ PROCESO MAESTRO FALLÓ")
        print("="*80)
        print("Se detectaron problemas críticos:")
        
        for script_name, result in results.items():
            if not result["success"] and result["critical"]:
                print(f"❌ {script_name}: {result['error']}")
        
        print()
        print("ACCIONES RECOMENDADAS:")
        print("1. Revisar logs detallados en master_autonomous.log")
        print("2. Ejecutar scripts individuales para más detalles")
        print("3. Verificar conectividad de red")
        print("4. Verificar que los puertos 8000 y 3000 estén libres")
        print("5. Re-ejecutar este script maestro")
        print()
        print("PROYECTO REQUIERE ATENCIÓN ⚠️")
    
    # Guardar reporte detallado
    report_path = "master_autonomous_report.txt"
    with open(report_path, "w", encoding="utf-8") as f:
        f.write(f"REPORTE MAESTRO AUTÓNOMO\n")
        f.write(f"Timestamp: {time.ctime()}\n")
        f.write(f"Tiempo total: {total_time:.2f} segundos\n")
        f.write(f"Éxito general: {overall_success}\n\n")
        
        for script_name, result in results.items():
            f.write(f"=== {script_name} ===\n")
            f.write(f"Éxito: {result['success']}\n")
            f.write(f"Crítico: {result['critical']}\n")
            f.write(f"Output:\n{result['output']}\n")
            f.write(f"Error:\n{result['error']}\n\n")
    
    logger.info(f"📄 Reporte detallado guardado en: {report_path}")
    
    # Retornar código de salida
    return 0 if overall_success else 1

if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        logger.info("❌ Proceso interrumpido por el usuario")
        sys.exit(1)
    except Exception as e:
        logger.error(f"❌ Error inesperado: {e}")
        sys.exit(1)
