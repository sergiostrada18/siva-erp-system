#!/usr/bin/env python3
"""
Script para analizar errores por carpetas en Flutter
"""

import subprocess
import re
import os

def analyze_errors_by_folder():
    """Analiza errores de Flutter agrupados por carpeta"""
    
    # Ejecutar flutter analyze
    try:
        result = subprocess.run(['flutter', 'analyze'], 
                              capture_output=True, 
                              text=True, 
                              cwd='.')
        
        output = result.stdout + result.stderr
        
        # Extraer líneas con errores
        error_lines = []
        for line in output.split('\n'):
            if 'error' in line.lower() and 'lib/' in line:
                error_lines.append(line.strip())
        
        # Agrupar por carpeta
        errors_by_folder = {}
        
        for line in error_lines:
            # Buscar el path del archivo
            match = re.search(r'lib/([^/]+)', line)
            if match:
                folder = match.group(1)
                if folder not in errors_by_folder:
                    errors_by_folder[folder] = []
                errors_by_folder[folder].append(line)
        
        # Mostrar resultados
        print("🔍 ANÁLISIS DE ERRORES POR CARPETA")
        print("=" * 50)
        
        if not errors_by_folder:
            print("✅ No se encontraron errores críticos en carpetas específicas")
            print("\nPosibles causas de los 1177 issues:")
            print("- Warnings (unused imports, etc.)")
            print("- Info messages (avoid_print, etc.)")
            print("- Deprecation warnings")
            return
        
        for folder, errors in sorted(errors_by_folder.items()):
            print(f"\n📁 {folder}/: {len(errors)} errores")
            for error in errors[:5]:  # Mostrar máximo 5 errores por carpeta
                print(f"   - {error}")
            if len(errors) > 5:
                print(f"   ... y {len(errors) - 5} más")
        
        print(f"\n📊 RESUMEN:")
        print(f"Total de carpetas con errores: {len(errors_by_folder)}")
        total_errors = sum(len(errors) for errors in errors_by_folder.values())
        print(f"Total de líneas de error encontradas: {total_errors}")
        
    except Exception as e:
        print(f"Error ejecutando análisis: {e}")

if __name__ == "__main__":
    analyze_errors_by_folder()
