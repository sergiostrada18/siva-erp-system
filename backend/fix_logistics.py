#!/usr/bin/env python3
"""
Script para corregir los errores de AuditService en logistics.py
"""

def fix_logistics_endpoints():
    file_path = "app/api/v1/endpoints/logistics.py"
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Corregir ActionType.READ a ActionType.VIEW
    content = content.replace('ActionType.READ', 'ActionType.VIEW')
    
    # Corregir formato antiguo de log_action
    # Buscar y reemplazar patrones de formato antiguo
    import re
    
    # Patrón para encontrar las llamadas antiguas a log_action
    old_pattern = r'await AuditService\.log_action\(\s*user_id=str\(current_user\.id\),\s*action=ActionType\.(\w+),\s*resource_type="([^"]+)",\s*(?:resource_id=([^,]+),\s*)?details=f?"([^"]+)",\s*ip_address=request\.client\.host if request\.client else None\s*\)'
    
    def replace_audit_call(match):
        action_type = match.group(1)
        resource_type = match.group(2)
        resource_id = match.group(3) if match.group(3) else 'None'
        details = match.group(4)
        
        if resource_id and resource_id != 'None':
            return f'''await AuditService.log_action(
            action_type=ActionType.{action_type},
            description=f"{details}",
            user=current_user,
            request=request,
            resource_type="{resource_type}",
            resource_id={resource_id}
        )'''
        else:
            return f'''await AuditService.log_action(
            action_type=ActionType.{action_type},
            description=f"{details}",
            user=current_user,
            request=request,
            resource_type="{resource_type}"
        )'''
    
    # Aplicar los reemplazos
    content = re.sub(old_pattern, replace_audit_call, content, flags=re.MULTILINE | re.DOTALL)
    
    # Escribir el archivo corregido
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("✅ Archivo logistics.py corregido")

if __name__ == "__main__":
    fix_logistics_endpoints()
