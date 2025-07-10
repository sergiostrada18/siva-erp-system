#!/usr/bin/env python3
"""
🤖 GitHub Copilot Code Commenting Tool
📋 Inserta comentarios estándar automáticamente en el código

Este script debe ser usado para agregar comentarios de referencia
a las guías en archivos nuevos o existentes.
"""

import os
import re
from pathlib import Path
from typing import Dict, List

class CopilotCommenter:
    def __init__(self, project_root: str):
        self.project_root = Path(project_root)
        
        # Templates de comentarios por tipo de archivo
        self.comment_templates = {
            "dart_model": """// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación""",
            
            "dart_screen": """// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable""",
            
            "dart_service": """// 📋 REF: API_INTEGRATION_GUIDE.md - API Conventions
// 🔐 Incluir headers de autorización en requests protegidos""",
            
            "python_endpoint": """# 📋 REF: API_INTEGRATION_GUIDE.md - Endpoint Standards
# ⚠️  IMPORTANTE: Siempre usar _id para operaciones CRUD""",
            
            "python_model": """# 📋 REF: API_INTEGRATION_GUIDE.md - Response Structure
# ✅ Incluir tanto _id como código human-readable en respuestas""",
        }
    
    def add_comments_to_file(self, file_path: Path, comment_type: str) -> bool:
        """Agrega comentarios estándar a un archivo"""
        if not file_path.exists():
            print(f"❌ Archivo no encontrado: {file_path}")
            return False
        
        if comment_type not in self.comment_templates:
            print(f"❌ Tipo de comentario no válido: {comment_type}")
            return False
        
        content = file_path.read_text(encoding='utf-8')
        template = self.comment_templates[comment_type]
        
        # Verificar si ya tiene comentarios de referencia
        if "REF: API_INTEGRATION_GUIDE.md" in content:
            print(f"ℹ️  {file_path.name} ya tiene comentarios de referencia")
            return True
        
        # Insertar comentarios según el tipo de archivo
        if file_path.suffix == ".dart":
            content = self._insert_dart_comments(content, template, file_path)
        elif file_path.suffix == ".py":
            content = self._insert_python_comments(content, template, file_path)
        else:
            print(f"⚠️  Tipo de archivo no soportado: {file_path.suffix}")
            return False
        
        # Escribir archivo modificado
        file_path.write_text(content, encoding='utf-8')
        print(f"✅ Comentarios agregados a {file_path.name}")
        return True
    
    def _insert_dart_comments(self, content: str, template: str, file_path: Path) -> str:
        """Inserta comentarios en archivos Dart"""
        lines = content.split('\n')
        
        # Buscar dónde insertar según el tipo
        if "models" in str(file_path):
            # En modelos, insertar antes de la clase
            for i, line in enumerate(lines):
                if line.strip().startswith('class ') and '{' in line:
                    lines.insert(i, template)
                    lines.insert(i+1, "")
                    break
        
        elif "screens" in str(file_path):
            # En screens, insertar antes de métodos de navegación
            for i, line in enumerate(lines):
                if 'context.go(' in line or 'Navigator.' in line:
                    # Buscar el método que contiene esta línea
                    method_start = i
                    while method_start > 0 and not lines[method_start].strip().endswith('{'):
                        method_start -= 1
                    lines.insert(method_start, template)
                    lines.insert(method_start+1, "")
                    break
        
        elif "services" in str(file_path):
            # En servicios, insertar después de imports
            import_end = 0
            for i, line in enumerate(lines):
                if line.startswith('import '):
                    import_end = i + 1
            lines.insert(import_end + 1, template)
            lines.insert(import_end + 2, "")
        
        return '\n'.join(lines)
    
    def _insert_python_comments(self, content: str, template: str, file_path: Path) -> str:
        """Inserta comentarios en archivos Python"""
        lines = content.split('\n')
        
        # En endpoints, insertar antes de decoradores de router
        if "api" in str(file_path):
            for i, line in enumerate(lines):
                if line.strip().startswith('@router.'):
                    lines.insert(i, template)
                    lines.insert(i+1, "")
                    break
        
        # En modelos, insertar después de imports
        elif "models" in str(file_path):
            import_end = 0
            for i, line in enumerate(lines):
                if line.startswith('from ') or line.startswith('import '):
                    import_end = i + 1
            lines.insert(import_end + 1, template)
            lines.insert(import_end + 2, "")
        
        return '\n'.join(lines)
    
    def auto_comment_project(self):
        """Agrega comentarios automáticamente a archivos del proyecto"""
        print("🤖 GitHub Copilot - Agregando comentarios estándar...")
        
        # Mapeo de archivos a tipos de comentarios
        file_patterns = [
            ("frontend/lib/models/*.dart", "dart_model"),
            ("frontend/lib/screens/*_screen.dart", "dart_screen"),
            ("frontend/lib/services/*.dart", "dart_service"),
            ("backend/app/api/v1/*.py", "python_endpoint"),
            ("backend/app/models/*.py", "python_model"),
        ]
        
        for pattern, comment_type in file_patterns:
            files = list(self.project_root.glob(pattern))
            for file_path in files:
                self.add_comments_to_file(file_path, comment_type)

def main():
    """Función principal"""
    commenter = CopilotCommenter("c:\\Users\\sergio\\fastapi-erp")
    commenter.auto_comment_project()

if __name__ == "__main__":
    main()
