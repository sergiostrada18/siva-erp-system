#!/usr/bin/env python3
"""
Script para identificar archivos seguros para eliminar después de Clean Architecture.
"""

import os
import re
import glob
from pathlib import Path

def main():
    root_dir = os.path.dirname(os.path.abspath(__file__))
    frontend_lib = os.path.join(root_dir, 'frontend', 'lib')
    
    print("🔍 ANÁLISIS DE ARCHIVOS SEGUROS PARA ELIMINAR")
    print("=" * 50)
    
    # Lista de archivos que identificamos anteriormente como potencialmente eliminables
    target_files = [
        'asset_detail_tabbed_screen.dart',
        'asset_form_screen.dart', 
        'asset_view_screen.dart',
        'crane_selection_screen.dart',
        'custody_assign_screen.dart',
        'custody_management_screen.dart',
        'assets_screen.dart',  # vs assets_screen_clean.dart que está en uso
        'assets_screen_new.dart',
        'employees_screen_clean.dart',  # vs employees_screen.dart que está en uso
        'employees_screen_simple.dart',
        'employee_form_screen_new.dart',
        'dashboard_screen_new.dart',
        'inventory_screen_final.dart',
        'inventory_screen_new.dart',
        'procurement_screen_new.dart'
    ]
    
    # Verificar qué archivos existen
    existing_files = []
    screens_dir = os.path.join(frontend_lib, 'screens')
    
    for file_name in target_files:
        file_path = os.path.join(screens_dir, file_name)
        if os.path.exists(file_path):
            existing_files.append(file_name)
    
    print(f"📁 Archivos existentes de la lista objetivo: {len(existing_files)}")
    for file in existing_files:
        print(f"   - {file}")
    
    print("\n🔍 Buscando referencias en archivos Dart...")
    
    # Buscar todas las referencias en archivos Dart
    dart_files = glob.glob(os.path.join(frontend_lib, '**', '*.dart'), recursive=True)
    
    safe_files = []
    unsafe_files = []
    
    for file_name in existing_files:
        references = []
        base_name = file_name.replace('.dart', '')
        
        # Buscar referencias en todos los archivos Dart
        for dart_file in dart_files:
            try:
                with open(dart_file, 'r', encoding='utf-8') as f:
                    content = f.read()
                    
                # Buscar varias formas de referencia
                patterns = [
                    rf"import\s+['\"].*{re.escape(file_name)}['\"]",
                    rf"import\s+['\"].*{re.escape(base_name)}['\"]",
                    rf"{re.escape(base_name)}",
                ]
                
                for pattern in patterns:
                    if re.search(pattern, content, re.IGNORECASE):
                        rel_path = os.path.relpath(dart_file, root_dir)
                        references.append(rel_path)
                        break  # No necesitamos múltiples matches del mismo archivo
                        
            except Exception as e:
                continue
        
        if not references:
            safe_files.append(file_name)
        else:
            unsafe_files.append((file_name, references))
    
    print("\n📋 RESULTADO DEL ANÁLISIS:")
    print("-" * 30)
    
    print(f"\n✅ ARCHIVOS SEGUROS PARA ELIMINAR ({len(safe_files)}):")
    for file in safe_files:
        print(f"   - {file}")
    
    print(f"\n⚠️  ARCHIVOS EN USO ({len(unsafe_files)}):")
    for file, refs in unsafe_files:
        print(f"   - {file}")
        print(f"     Referencias en: {len(refs)} archivo(s)")
        for ref in refs[:3]:  # Mostrar máximo 3
            print(f"       * {ref}")
        if len(refs) > 3:
            print(f"       ... y {len(refs) - 3} más")
    
    # Verificar específicamente el sistema de routing
    print(f"\n🛣️  VERIFICACIÓN DEL SISTEMA DE ROUTING:")
    app_router_path = os.path.join(frontend_lib, 'utils', 'app_router.dart')
    app_routes_path = os.path.join(frontend_lib, 'routes', 'app_routes.dart')
    
    if os.path.exists(app_router_path):
        print("   ✅ app_router.dart existe (sistema activo)")
    
    if os.path.exists(app_routes_path):
        print("   ❓ app_routes.dart existe (posiblemente obsoleto)")
        
        # Verificar si app_routes.dart está siendo usado
        main_dart = os.path.join(frontend_lib, 'main.dart')
        with open(main_dart, 'r', encoding='utf-8') as f:
            main_content = f.read()
            
        if 'app_routes.dart' in main_content:
            print("     ⚠️  app_routes.dart está siendo importado en main.dart")
        else:
            print("     ✅ app_routes.dart NO está siendo usado en main.dart")
    
    print(f"\n🎯 RECOMENDACIÓN:")
    if safe_files:
        print(f"   ✅ Puedes eliminar {len(safe_files)} archivo(s) de forma segura")
        print("   📝 Lista de archivos seguros guardada arriba")
    else:
        print("   ⚠️  No se encontraron archivos seguros para eliminar")
        print("   🔍 Todos los archivos analizados están siendo referenciados")

if __name__ == "__main__":
    main()
