#!/usr/bin/env python3
"""
Script para analizar qué archivos pueden eliminarse de forma segura
después de implementar Clean Architecture para custody.
"""

import os
import re
import glob
from pathlib import Path

def find_file_references(root_dir, file_patterns):
    """Busca referencias a archivos específicos en todo el proyecto"""
    results = {}
    
    # Archivos a buscar
    target_files = [
        'asset_detail_tabbed_screen.dart',
        'asset_form_screen.dart', 
        'asset_view_screen.dart',
        'crane_selection_screen.dart',
        'custody_assign_screen.dart',
        'custody_management_screen.dart',
        'assets_screen.dart',
        'assets_screen_new.dart',
        'employees_screen_clean.dart',
        'employees_screen_simple.dart',
        'employee_form_screen_new.dart',
        'dashboard_screen_new.dart',
        'inventory_screen_final.dart',
        'inventory_screen_new.dart',
        'procurement_screen_new.dart'
    ]
    
    for file_name in target_files:
        results[file_name] = {
            'exists': False,
            'references': [],
            'safe_to_delete': True
        }
    
    # Buscar archivos existentes
    for file_name in target_files:
        file_path = os.path.join(root_dir, 'frontend', 'lib', 'screens', file_name)
        if os.path.exists(file_path):
            results[file_name]['exists'] = True
    
    # Buscar referencias en archivos Dart
    dart_files = glob.glob(os.path.join(root_dir, 'frontend', 'lib', '**', '*.dart'), recursive=True)
    
    for dart_file in dart_files:
        try:
            with open(dart_file, 'r', encoding='utf-8') as f:
                content = f.read()
                
                for file_name in target_files:
                    # Buscar importaciones y referencias
                    base_name = file_name.replace('.dart', '')
                    patterns = [
                        f"import.*{file_name}",
                        f"import.*{base_name}",
                        f"from '{base_name}'",
                        f'from "{base_name}"',
                        f"'{base_name}'",
                        f'"{base_name}"',
                        # Buscar nombres de clase que podrían estar en estos archivos
                        f"{base_name.title().replace('_', '')}",
                    ]
                    
                    for pattern in patterns:
                        if re.search(pattern, content, re.IGNORECASE):
                            results[file_name]['references'].append({
                                'file': dart_file,
                                'pattern': pattern
                            })
                            results[file_name]['safe_to_delete'] = False
                            
        except Exception as e:
            print(f"Error leyendo {dart_file}: {e}")
    
    return results

def analyze_router_usage(root_dir):
    """Analiza qué sistema de routing está en uso"""
    main_dart = os.path.join(root_dir, 'frontend', 'lib', 'main.dart')
    
    try:
        with open(main_dart, 'r', encoding='utf-8') as f:
            content = f.read()
            
        if 'app_router.dart' in content:
            return 'app_router.dart'
        elif 'app_routes.dart' in content:
            return 'app_routes.dart'
        else:
            return 'unknown'
            
    except Exception as e:
        print(f"Error analizando main.dart: {e}")
        return 'error'

def main():
    root_dir = os.path.dirname(os.path.abspath(__file__))
    
    print("🔍 ANÁLISIS DE ARCHIVOS SEGUROS PARA ELIMINAR")
    print("=" * 50)
    
    # Analizar sistema de routing
    router_system = analyze_router_usage(root_dir)
    print(f"📍 Sistema de routing en uso: {router_system}")
    print()
    
    # Analizar referencias de archivos
    results = find_file_references(root_dir, [])
    
    safe_files = []
    unsafe_files = []
    
    print("📁 ESTADO DE ARCHIVOS:")
    print("-" * 30)
    
    for file_name, data in results.items():
        if not data['exists']:
            print(f"❌ {file_name} - No existe")
            continue
            
        if data['safe_to_delete']:
            print(f"✅ {file_name} - SEGURO PARA ELIMINAR")
            safe_files.append(file_name)
        else:
            print(f"⚠️  {file_name} - EN USO")
            unsafe_files.append(file_name)
            print(f"   Referencias encontradas: {len(data['references'])}")
            for ref in data['references'][:3]:  # Mostrar máximo 3 referencias
                rel_path = os.path.relpath(ref['file'], root_dir)
                print(f"   - {rel_path}")
            if len(data['references']) > 3:
                print(f"   ... y {len(data['references']) - 3} más")
    
    print()
    print("📋 RESUMEN:")
    print("-" * 20)
    print(f"✅ Archivos seguros para eliminar: {len(safe_files)}")
    print(f"⚠️  Archivos en uso: {len(unsafe_files)}")
    
    if safe_files:
        print("\n🗑️  ARCHIVOS SEGUROS PARA ELIMINAR:")
        for file in safe_files:
            print(f"   - {file}")
    
    if unsafe_files:
        print("\n🚫 ARCHIVOS QUE NO SE DEBEN ELIMINAR:")
        for file in unsafe_files:
            print(f"   - {file}")

if __name__ == "__main__":
    main()
