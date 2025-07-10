#!/usr/bin/env python3
"""
🔍 ERP Code Convention Validator
📋 REF: API_INTEGRATION_GUIDE.md & DEVELOPMENT_STANDARDS.md

Este script valida que el código siga las convenciones establecidas.
Ejecutar antes de commits importantes.
"""

import os
import re
import glob
from pathlib import Path

class ConventionValidator:
    def __init__(self):
        self.errors = []
        self.warnings = []
        self.project_root = Path(__file__).parent
        
    def validate_frontend(self):
        """Valida convenciones del frontend Flutter"""
        print("🔍 Validando Frontend...")
        
        # Buscar archivos Dart
        dart_files = glob.glob(str(self.project_root / "frontend/lib/**/*.dart"), recursive=True)
        
        for file_path in dart_files:
            self._validate_dart_file(file_path)
    
    def validate_backend(self):
        """Valida convenciones del backend FastAPI"""
        print("🔍 Validando Backend...")
        
        # Buscar archivos Python
        py_files = glob.glob(str(self.project_root / "backend/app/**/*.py"), recursive=True)
        
        for file_path in py_files:
            self._validate_python_file(file_path)
    
    def _validate_dart_file(self, file_path):
        """Valida archivo Dart específico"""
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
            lines = content.split('\n')
        
        file_name = os.path.basename(file_path)
        
        # 📋 REF: API_INTEGRATION_GUIDE.md - ID Mapping Convention
        # Verificar mapeo correcto de IDs en fromJson
        if 'fromJson' in content and '.fromJson(' in content:
            if "_id" in content and "json['_id']" not in content:
                self.warnings.append(f"⚠️  {file_name}: Posible mapeo incorrecto de _id en fromJson")
        
        # 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns  
        # Verificar navegación con IDs correctos
        nav_pattern = r"context\.go\(['\"][^'\"]*\$\{[^}]*\.(\w+)\}"
        nav_matches = re.findall(nav_pattern, content)
        for match in nav_matches:
            if match.endswith('Id') and match != 'id':  # employeeId, assetId, etc.
                self.errors.append(f"❌ {file_name}: Navegación usa .{match} en lugar de .id")
        
        # 📋 REF: API_INTEGRATION_GUIDE.md - UI Standards
        # Verificar colores hardcoded
        color_pattern = r"Color\(0x[A-Fa-f0-9]{8}\)"
        standard_colors = [
            "0xFF3B82F6",  # Primary blue
            "0xFF1E293B",  # Dark gray
            "0xFF64748B",  # Medium gray  
            "0xFFF8FAFC",  # Light gray
            "0xFF10B981",  # Green
            "0xFFF59E0B",  # Orange
            "0xFFEF4444",  # Red
            "0xFF8B5CF6",  # Purple
        ]
        
        color_matches = re.findall(color_pattern, content)
        for color in color_matches:
            if color not in standard_colors:
                self.warnings.append(f"⚠️  {file_name}: Color no estándar: {color}")
        
        # Verificar border radius estándar (16px para containers, 8px para botones)
        radius_pattern = r"BorderRadius\.circular\((\d+)\)"
        radius_matches = re.findall(radius_pattern, content)
        for radius in radius_matches:
            if radius not in ['8', '12', '16']:
                self.warnings.append(f"⚠️  {file_name}: Border radius no estándar: {radius}px")
    
    def _validate_python_file(self, file_path):
        """Valida archivo Python específico"""
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        file_name = os.path.basename(file_path)
        
        # 📋 REF: API_INTEGRATION_GUIDE.md - Endpoint Standards
        # Verificar endpoints que usan parámetros de ID
        if '@router.' in content:
            # Buscar endpoints con parámetros
            endpoint_pattern = r'@router\.\w+\(["\']([^"\']+)["\']'
            endpoints = re.findall(endpoint_pattern, content)
            
            for endpoint in endpoints:
                if '{' in endpoint and '}' in endpoint:
                    # Extraer parámetros
                    params = re.findall(r'\{([^}]+)\}', endpoint)
                    for param in params:
                        if param.endswith('_id') and 'employee_id' not in param:
                            self.warnings.append(f"⚠️  {file_name}: Endpoint usa {param}, verificar si debe ser _id")
        
        # Verificar responses que incluyen tanto _id como código
        if 'return {' in content or 'return dict(' in content:
            if '"_id"' not in content and "'_id'" not in content:
                if 'id' in content:
                    self.warnings.append(f"⚠️  {file_name}: Response podría necesitar incluir _id")
    
    def print_results(self):
        """Imprime resultados de validación"""
        print("\n" + "="*60)
        print("📋 RESULTADOS DE VALIDACIÓN")
        print("="*60)
        
        if not self.errors and not self.warnings:
            print("✅ ¡Código cumple con todas las convenciones!")
            return True
        
        if self.errors:
            print(f"\n❌ ERRORES ({len(self.errors)}):")
            for error in self.errors:
                print(f"  {error}")
        
        if self.warnings:
            print(f"\n⚠️  ADVERTENCIAS ({len(self.warnings)}):")
            for warning in self.warnings:
                print(f"  {warning}")
        
        print(f"\n📋 REFERENCIAS:")
        print(f"  - API_INTEGRATION_GUIDE.md")
        print(f"  - DEVELOPMENT_STANDARDS.md")
        
        return len(self.errors) == 0
    
    def validate_all(self):
        """Ejecuta todas las validaciones"""
        print("🔍 Iniciando validación de convenciones...")
        print("📋 REF: API_INTEGRATION_GUIDE.md & DEVELOPMENT_STANDARDS.md")
        print("-" * 60)
        
        self.validate_frontend()
        self.validate_backend()
        
        return self.print_results()

def main():
    validator = ConventionValidator()
    success = validator.validate_all()
    
    if not success:
        print("\n💡 SUGERENCIAS:")
        print("  1. Revisar API_INTEGRATION_GUIDE.md")
        print("  2. Usar templates de DEVELOPMENT_STANDARDS.md")
        print("  3. Corregir errores antes de continuar")
        exit(1)
    else:
        print("\n🎉 ¡Listo para continuar con el desarrollo!")

if __name__ == "__main__":
    main()
