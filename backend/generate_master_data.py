"""
📋 REF: API_INTEGRATION_GUIDE.md - Master Script for Complete ERP Data Generation
⚠️  CRÍTICO: Script maestro para generar datos de prueba completos del sistema ERP
"""
import asyncio
import sys
import os
from datetime import datetime

# Agregamos el directorio backend al path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'backend'))

class ERPMasterDataGenerator:
    """Generador maestro de datos para todo el sistema ERP"""
    
    def __init__(self):
        self.scripts = [
            {
                "name": "Usuarios",
                "script": "generate_users_data.py",
                "description": "Genera usuarios base del sistema"
            },
            {
                "name": "Empleados", 
                "script": "generate_employees_data.py",
                "description": "Genera empleados para todos los departamentos"
            },
            {
                "name": "Proveedores",
                "script": "generate_suppliers_data.py", 
                "description": "Genera proveedores para el módulo de compras"
            },
            {
                "name": "Activos IT",
                "script": "create_it_test_data.py",
                "description": "Genera activos IT y datos relacionados"
            },
            {
                "name": "Logística",
                "script": "create_logistics_test_data.py",
                "description": "Genera activos logísticos, mantenimiento, combustible"
            },
            {
                "name": "Resguardos",
                "script": "generate_custody_data.py",
                "description": "Genera resguardos de activos"
            },
            {
                "name": "Requisiciones",
                "script": "generate_requisitions_data.py",
                "description": "Genera requisiciones de compra"
            },
            {
                "name": "Cotizaciones",
                "script": "generate_quotations_data.py",
                "description": "Genera cotizaciones de proveedores"
            },
            {
                "name": "Notificaciones",
                "script": "generate_notifications_data.py",
                "description": "Genera notificaciones del sistema"
            }
        ]
        
    def print_header(self):
        """Imprime el encabezado del script"""
        print("=" * 80)
        print("🚀 GENERADOR MAESTRO DE DATOS ERP")
        print("=" * 80)
        print(f"📅 Iniciado: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"📋 Scripts a ejecutar: {len(self.scripts)}")
        print("=" * 80)
        
    def print_script_info(self, script_info, index):
        """Imprime información de un script"""
        print(f"\n{'='*50}")
        print(f"📂 SCRIPT {index + 1}/{len(self.scripts)}: {script_info['name']}")
        print(f"📄 Archivo: {script_info['script']}")
        print(f"📝 Descripción: {script_info['description']}")
        print(f"{'='*50}")
        
    async def run_script(self, script_path):
        """Ejecuta un script específico"""
        try:
            # Verificar si el archivo existe
            if not os.path.exists(script_path):
                print(f"❌ ERROR: Archivo no encontrado: {script_path}")
                return False
                
            # Ejecutar el script
            process = await asyncio.create_subprocess_exec(
                sys.executable, script_path,
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
                cwd=os.path.dirname(script_path)
            )
            
            stdout, stderr = await process.communicate()
            
            if process.returncode == 0:
                print(f"✅ Script ejecutado exitosamente")
                if stdout:
                    print(f"📊 Salida: {stdout.decode()}")
                return True
            else:
                print(f"❌ Error ejecutando script (código {process.returncode})")
                if stderr:
                    print(f"🔴 Error: {stderr.decode()}")
                return False
                
        except Exception as e:
            print(f"❌ Excepción ejecutando script: {e}")
            return False
            
    async def generate_all_data(self):
        """Ejecuta todos los scripts de generación de datos"""
        self.print_header()
        
        results = []
        
        for index, script_info in enumerate(self.scripts):
            self.print_script_info(script_info, index)
            
            script_path = os.path.join(os.path.dirname(__file__), script_info['script'])
            
            print(f"⏳ Ejecutando {script_info['name']}...")
            success = await self.run_script(script_path)
            
            results.append({
                "script": script_info['name'],
                "success": success
            })
            
            if success:
                print(f"✅ {script_info['name']} completado exitosamente")
            else:
                print(f"❌ {script_info['name']} falló")
                
        # Mostrar resumen final
        self.print_summary(results)
        
    def print_summary(self, results):
        """Imprime el resumen final de la ejecución"""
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
            print("   Todos los módulos del ERP tienen datos de prueba")
            print("   El sistema está listo para testing completo")
        else:
            print("⚠️  GENERACIÓN PARCIAL")
            print(f"   {failed} scripts fallaron")
            print("   Revisar errores y volver a ejecutar")
            
        print("=" * 80)

def main():
    """Función principal"""
    generator = ERPMasterDataGenerator()
    asyncio.run(generator.generate_all_data())

if __name__ == "__main__":
    main()
