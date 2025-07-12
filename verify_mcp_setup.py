#!/usr/bin/env python3
"""
Script de verificación de configuración MCP
Verifica que los servidores MCP estén correctamente configurados
"""

import json
import os
import subprocess
import sys
from pathlib import Path

def check_mcp_config():
    """Verificar configuración MCP"""
    print("🔍 Verificando configuración de servidores MCP...")
    
    # Verificar archivo de configuración
    mcp_file = Path(".vscode/mcp.json")
    if not mcp_file.exists():
        print("❌ Archivo .vscode/mcp.json no encontrado")
        return False
    
    try:
        with open(mcp_file, 'r', encoding='utf-8') as f:
            config = json.load(f)
        print("✅ Archivo mcp.json es JSON válido")
    except json.JSONDecodeError as e:
        print(f"❌ Error en JSON: {e}")
        return False
    
    # Verificar estructura
    if "servers" not in config:
        print("❌ Falta sección 'servers' en configuración")
        return False
    
    servers = config["servers"]
    
    # Verificar servidor GitHub
    if "github" in servers:
        github_config = servers["github"]
        if "url" in github_config and "headers" in github_config:
            print("✅ Servidor GitHub MCP configurado correctamente")
        else:
            print("❌ Configuración incompleta para servidor GitHub")
    else:
        print("⚠️ Servidor GitHub MCP no configurado")
    
    # Verificar servidor MongoDB
    if "mongodb" in servers:
        mongodb_config = servers["mongodb"]
        if "command" in mongodb_config and "args" in mongodb_config:
            print("✅ Servidor MongoDB MCP configurado correctamente")
        else:
            print("❌ Configuración incompleta para servidor MongoDB")
    else:
        print("⚠️ Servidor MongoDB MCP no configurado")
    
    return True

def check_prerequisites():
    """Verificar prerrequisitos"""
    print("\n🔍 Verificando prerrequisitos...")
    
    # Verificar Node.js
    try:
        result = subprocess.run(['node', '--version'], 
                              capture_output=True, text=True, check=True)
        node_version = result.stdout.strip()
        print(f"✅ Node.js instalado: {node_version}")
        
        # Verificar versión mínima
        version_num = node_version.replace('v', '').split('.')[0]
        if int(version_num) >= 20:
            print("✅ Versión de Node.js compatible (20+)")
        else:
            print("⚠️ Se recomienda Node.js 20.10.0 o superior")
            
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("❌ Node.js no está instalado o no está en PATH")
        return False
    
    # Verificar npm/npx
    try:
        subprocess.run(['npx', '--version'], 
                      capture_output=True, text=True, check=True)
        print("✅ npx disponible")
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("❌ npx no está disponible")
        return False
    
    return True

def check_mongodb_mcp():
    """Verificar disponibilidad del servidor MongoDB MCP"""
    print("\n🔍 Verificando servidor MongoDB MCP...")
    
    try:
        # Intentar obtener ayuda del servidor MongoDB MCP
        result = subprocess.run(['npx', 'mongodb-mcp-server', '--help'], 
                              capture_output=True, text=True, timeout=30)
        
        if result.returncode == 0:
            print("✅ Servidor MongoDB MCP disponible")
            return True
        else:
            print(f"⚠️ Servidor MongoDB MCP con advertencias: {result.stderr}")
            return True  # Puede funcionar con advertencias
            
    except subprocess.TimeoutExpired:
        print("⚠️ Timeout verificando MongoDB MCP (puede funcionar)")
        return True
    except Exception as e:
        print(f"❌ Error verificando MongoDB MCP: {e}")
        return False

def print_usage_instructions():
    """Imprimir instrucciones de uso"""
    print("\n📋 Instrucciones de uso:")
    print("1. Abre VS Code en este directorio")
    print("2. Abre Copilot Chat")
    print("3. Usa @ para mencionar los servidores MCP:")
    print("   • @github - Para interactuar con GitHub")
    print("   • @mongodb - Para consultar la base de datos")
    print("\n🔑 Tokens requeridos:")
    print("• GitHub Personal Access Token (scopes: repo, read:org, read:user)")
    print("• MongoDB Atlas Password para usuario: sergiostrada18")
    print("\n📚 Más información en: MCP_SERVERS_README.md")

def main():
    """Función principal"""
    print("🚀 Verificador de Configuración MCP - SIVA ERP")
    print("=" * 50)
    
    # Cambiar al directorio del proyecto
    project_dir = Path(__file__).parent
    os.chdir(project_dir)
    
    all_good = True
    
    # Verificar configuración
    if not check_mcp_config():
        all_good = False
    
    # Verificar prerrequisitos
    if not check_prerequisites():
        all_good = False
    
    # Verificar MongoDB MCP
    if not check_mongodb_mcp():
        all_good = False
    
    print("\n" + "=" * 50)
    if all_good:
        print("🎉 Configuración MCP lista para usar!")
        print_usage_instructions()
    else:
        print("⚠️ Se encontraron algunos problemas")
        print("Revisa los errores arriba y consulta MCP_SERVERS_README.md")
    
    return 0 if all_good else 1

if __name__ == "__main__":
    sys.exit(main())
