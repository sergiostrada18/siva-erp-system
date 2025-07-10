#!/usr/bin/env python3
"""
🤖 GitHub Copilot Validation System for ERP Project
📋 REF: API_INTEGRATION_GUIDE.md, DEVELOPMENT_STANDARDS.md

Este script debe ser ejecutado por GitHub Copilot antes de confirmar cambios
en el código para asegurar el cumplimiento de estándares del proyecto.
"""

import os
import re
import json
from typing import List, Dict, Tuple
from pathlib import Path

class CopilotValidator:
    def __init__(self, project_root: str):
        self.project_root = Path(project_root)
        self.errors = []
        self.warnings = []
        self.info = []
        
    def validate_all(self) -> Dict[str, List[str]]:
        """Ejecuta todas las validaciones del proyecto"""
        print("GitHub Copilot - Validando codigo segun estandares ERP...")
        
        # Validaciones principales
        self._validate_id_usage()
        self._validate_navigation_patterns()
        self._validate_api_endpoints()
        self._validate_ui_standards()
        self._validate_documentation_references()
        self._validate_file_structure()
        
        return {
            "errors": self.errors,
            "warnings": self.warnings,
            "info": self.info
        }
    
    def _validate_id_usage(self):
        """Valida el uso correcto de IDs según API_INTEGRATION_GUIDE.md"""
        print("  Validando uso de IDs...")
        
        # Frontend - modelos Dart
        dart_files = list(self.project_root.glob("frontend/lib/models/*.dart"))
        for file_path in dart_files:
            content = file_path.read_text(encoding='utf-8')
            
            # Verificar mapeo correcto de _id
            if 'fromJson' in content:
                if "json['_id']" not in content and "json['id']" not in content:
                    self.errors.append(
                        f"ERROR {file_path.relative_to(self.project_root)}: "
                        f"fromJson debe mapear _id del backend. REF: API_INTEGRATION_GUIDE.md"
                    )
                
                # Verificar comentarios de referencia
                if "REF: API_INTEGRATION_GUIDE.md" not in content:
                    self.warnings.append(
                        f"WARN {file_path.relative_to(self.project_root)}: "
                        f"Agregar comentario REF: API_INTEGRATION_GUIDE.md en fromJson"
                    )
        
        # Backend - endpoints Python
        py_files = list(self.project_root.glob("backend/app/api/v1/*.py"))
        for file_path in py_files:
            content = file_path.read_text(encoding='utf-8')
            
            # Verificar que endpoints usen _id correctamente
            if re.search(r'@router\.(get|put|delete)\(".*{.*_id.*}"', content):
                if "REF: API_INTEGRATION_GUIDE.md" not in content:
                    self.warnings.append(
                        f"WARN {file_path.relative_to(self.project_root)}: "
                        f"Endpoint CRUD debe incluir comentario REF: API_INTEGRATION_GUIDE.md"
                    )
    
    def _validate_navigation_patterns(self):
        """Valida patrones de navegación en Flutter"""
        print("  Validando patrones de navegacion...")
        
        screen_files = list(self.project_root.glob("frontend/lib/screens/*_screen.dart"))
        for file_path in screen_files:
            content = file_path.read_text(encoding='utf-8')
            
            # Buscar navegación incorrecta con códigos humanos
            incorrect_nav = re.findall(r'context\.go\(.*\$\{.*\.(employee_?id|asset_?id|customer_?id)', content)
            if incorrect_nav:
                self.errors.append(
                    f"ERROR {file_path.relative_to(self.project_root)}: "
                    f"Navegacion debe usar .id (ObjectId), no codigos humanos. "
                    f"REF: API_INTEGRATION_GUIDE.md - Navigation Patterns"
                )
            
            # Verificar navegación correcta
            correct_nav = re.findall(r'context\.go\(.*\$\{.*\.id\}', content)
            if correct_nav and "REF: API_INTEGRATION_GUIDE.md" not in content:
                self.info.append(
                    f"INFO {file_path.relative_to(self.project_root)}: "
                    f"Navegacion correcta detectada, considerar agregar comentario de referencia"
                )
    
    def _validate_api_endpoints(self):
        """Valida estructura de endpoints del backend"""
        print("  Validando endpoints de API...")
        
        api_files = list(self.project_root.glob("backend/app/api/v1/*.py"))
        for file_path in api_files:
            content = file_path.read_text(encoding='utf-8')
            
            # Verificar autenticación en endpoints protegidos
            if "@router." in content:
                if "Depends(get_current_user)" not in content and "public" not in file_path.name:
                    self.warnings.append(
                        f"WARN {file_path.relative_to(self.project_root)}: "
                        f"Verificar si endpoints requieren autenticacion. "
                        f"REF: API_INTEGRATION_GUIDE.md - Authentication"
                    )
    
    def _validate_ui_standards(self):
        """Valida estándares de UI según DEVELOPMENT_STANDARDS.md"""
        print("  Validando estandares de UI...")
        
        ui_files = list(self.project_root.glob("frontend/lib/screens/*.dart"))
        ui_files.extend(list(self.project_root.glob("frontend/lib/widgets/*.dart")))
        
        for file_path in ui_files:
            content = file_path.read_text(encoding='utf-8')
            
            # Verificar uso de colores estándar
            if "Color(0x" in content:
                if "AppColors.primary" not in content and "Colors." not in content:
                    self.warnings.append(
                        f"WARN {file_path.relative_to(self.project_root)}: "
                        f"Usar AppColors en lugar de colores hardcoded. "
                        f"REF: DEVELOPMENT_STANDARDS.md - UI Standards"
                    )
            
            # Verificar border radius estándar
            radius_matches = re.findall(r'BorderRadius\.circular\((\d+)', content)
            non_standard_radius = [r for r in radius_matches if int(r) not in [8, 12, 16]]
            if non_standard_radius:
                self.warnings.append(
                    f"WARN {file_path.relative_to(self.project_root)}: "
                    f"Border radius no estandar: {non_standard_radius}. Usar 8, 12, o 16. "
                    f"REF: DEVELOPMENT_STANDARDS.md - UI Standards"
                )
    
    def _validate_documentation_references(self):
        """Valida que el código tenga referencias a documentación"""
        print("  Validando referencias a documentacion...")
        
        # Archivos críticos que deben tener referencias
        critical_files = [
            "frontend/lib/models/employee.dart",
            "frontend/lib/screens/employees_screen.dart",
            "frontend/lib/services/api_service.dart",
            "backend/app/api/v1/employees.py",
            "backend/app/api/v1/assets.py"
        ]
        
        for file_rel_path in critical_files:
            file_path = self.project_root / file_rel_path
            if file_path.exists():
                content = file_path.read_text(encoding='utf-8')
                if "REF: API_INTEGRATION_GUIDE.md" not in content:
                    self.warnings.append(
                        f"WARN {file_rel_path}: "
                        f"Archivo critico debe incluir REF: API_INTEGRATION_GUIDE.md"
                    )
    
    def _validate_file_structure(self):
        """Valida estructura de archivos del proyecto"""
        print("  Validando estructura de archivos...")
        
        required_files = [
            "API_INTEGRATION_GUIDE.md",
            "DEVELOPMENT_STANDARDS.md",
            "README_DEVELOPMENT.md"
        ]
        
        for file_name in required_files:
            if not (self.project_root / file_name).exists():
                self.errors.append(f"ERROR Archivo requerido faltante: {file_name}")
    
    def generate_copilot_report(self) -> str:
        """Genera reporte para GitHub Copilot"""
        report = ["GITHUB COPILOT - VALIDATION REPORT", "=" * 50]
        
        if self.errors:
            report.append("\nERRORES CRITICOS (debe corregir antes de continuar):")
            report.extend([f"   {error}" for error in self.errors])
        
        if self.warnings:
            report.append("\nADVERTENCIAS (recomendado corregir):")
            report.extend([f"   {warning}" for warning in self.warnings])
        
        if self.info:
            report.append("\nINFORMACION:")
            report.extend([f"   {info}" for info in self.info])
        
        if not self.errors and not self.warnings:
            report.append("\nVALIDACION COMPLETADA SIN PROBLEMAS")
        
        report.append("\nREFERENCIAS:")
        report.append("   - API_INTEGRATION_GUIDE.md")
        report.append("   - DEVELOPMENT_STANDARDS.md")
        report.append("   - README_DEVELOPMENT.md")
        
        return "\n".join(report)

def main():
    """Función principal para ejecución standalone"""
    validator = CopilotValidator("c:\\Users\\sergio\\fastapi-erp")
    results = validator.validate_all()
    print("\n" + validator.generate_copilot_report())
    
    # Exit codes para integración con scripts
    if results["errors"]:
        exit(1)
    elif results["warnings"]:
        exit(2)
    else:
        exit(0)

if __name__ == "__main__":
    main()
