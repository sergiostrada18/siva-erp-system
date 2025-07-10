"""
📋 REF: API_INTEGRATION_GUIDE.md - Simplified Complete Data Generation
⚠️  CRÍTICO: Script simplificado para generar datos de prueba completos
"""
import os
import subprocess
import sys
from datetime import datetime

def run_script(script_name, description):
    """Ejecuta un script específico"""
    print(f"\n{'='*60}")
    print(f"🚀 Ejecutando: {description}")
    print(f"📄 Script: {script_name}")
    print(f"{'='*60}")
    
    try:
        # Verificar si el archivo existe
        if not os.path.exists(script_name):
            print(f"❌ ERROR: Archivo no encontrado: {script_name}")
            return False
        
        # Ejecutar el script
        result = subprocess.run(
            [sys.executable, script_name],
            capture_output=True,
            text=True,
            timeout=300  # 5 minutos timeout
        )
        
        if result.returncode == 0:
            print(f"✅ {description} - EXITOSO")
            if result.stdout:
                print(f"📊 Salida:\n{result.stdout}")
            return True
        else:
            print(f"❌ {description} - ERROR (código {result.returncode})")
            if result.stderr:
                print(f"🔴 Error:\n{result.stderr}")
            return False
            
    except subprocess.TimeoutExpired:
        print(f"❌ {description} - TIMEOUT (más de 5 minutos)")
        return False
    except Exception as e:
        print(f"❌ {description} - EXCEPCIÓN: {e}")
        return False

def main():
    """Función principal"""
    print("=" * 80)
    print("🚀 GENERADOR MAESTRO DE DATOS ERP - VERSIÓN SIMPLIFICADA")
    print("=" * 80)
    print(f"📅 Iniciado: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 80)
    
    # Lista de scripts a ejecutar en orden
    scripts = [
        {
            "script": "generate_users_data.py",
            "description": "Usuarios base del sistema"
        },
        {
            "script": "generate_employees_data.py", 
            "description": "Empleados de todos los departamentos"
        },
        {
            "script": "create_it_test_data.py",
            "description": "Activos IT y datos relacionados"
        },
        {
            "script": "create_logistics_test_data.py",
            "description": "Activos logísticos y mantenimiento"
        }
    ]
    
    # Ejecutar cada script
    results = []
    for script_info in scripts:
        success = run_script(script_info["script"], script_info["description"])
        results.append({
            "script": script_info["description"],
            "success": success
        })
    
    # Mostrar resumen
    print("\n" + "=" * 80)
    print("📊 RESUMEN DE EJECUCIÓN")
    print("=" * 80)
    
    successful = sum(1 for r in results if r['success'])
    failed = len(results) - successful
    
    print(f"📈 Total de scripts: {len(results)}")
    print(f"✅ Exitosos: {successful}")
    print(f"❌ Fallidos: {failed}")
    print(f"📊 Tasa de éxito: {(successful/len(results)*100):.1f}%")
    
    print("\n📋 Detalle por script:")
    for result in results:
        status = "✅ EXITOSO" if result['success'] else "❌ FALLIDO"
        print(f"   {result['script']}: {status}")
    
    print("\n" + "=" * 80)
    
    if failed == 0:
        print("🎉 ¡GENERACIÓN COMPLETA EXITOSA!")
        print("   Los módulos principales del ERP tienen datos de prueba")
        print("   El sistema está listo para testing")
    else:
        print("⚠️  GENERACIÓN PARCIAL")
        print(f"   {failed} scripts fallaron")
        print("   Revisar errores individuales arriba")
    
    print("=" * 80)
    
    # Mostrar próximos pasos
    print("\n🔄 PRÓXIMOS PASOS:")
    print("1. Verificar que el backend esté corriendo (puerto 8000)")
    print("2. Verificar que el frontend esté corriendo (puerto 3000)")
    print("3. Probar la funcionalidad del módulo de logística")
    print("4. Verificar que los datos se muestren correctamente en el dashboard")
    print("5. Probar la navegación entre diferentes módulos")

if __name__ == "__main__":
    main()
