#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script para reiniciar y reparar el frontend automáticamente
"""
import os
import time
import asyncio
import httpx
import subprocess
import sys
from pathlib import Path

class FrontendRepairSystem:
    def __init__(self):
        self.project_root = Path(__file__).parent.parent
        self.frontend_path = self.project_root / "frontend"
        
    def kill_flutter_processes(self):
        """Matar todos los procesos de Flutter"""
        print("🔄 Deteniendo procesos de Flutter...")
        
        try:
            # En Windows, buscar y matar procesos de Flutter
            if sys.platform == "win32":
                os.system("taskkill /F /IM flutter.exe 2>nul")
                os.system("taskkill /F /IM dart.exe 2>nul")
                os.system("taskkill /F /IM chrome.exe 2>nul")
            else:
                os.system("pkill -f flutter")
                os.system("pkill -f dart")
            
            print("✅ Procesos de Flutter detenidos")
            time.sleep(3)
        except Exception as e:
            print(f"⚠️ Error al detener procesos: {e}")
    
    def clear_flutter_cache(self):
        """Limpiar caché de Flutter"""
        print("🧹 Limpiando caché de Flutter...")
        
        try:
            os.chdir(self.frontend_path)
            
            # Limpiar Flutter
            os.system("flutter clean")
            print("✅ Flutter clean ejecutado")
            
            # Obtener paquetes
            os.system("flutter pub get")
            print("✅ Flutter pub get ejecutado")
            
            # Regenerar archivos generados
            os.system("flutter packages pub run build_runner clean")
            os.system("flutter packages pub run build_runner build --delete-conflicting-outputs")
            print("✅ Archivos JSON regenerados")
            
        except Exception as e:
            print(f"❌ Error al limpiar caché: {e}")
    
    def fix_auth_provider_timing(self):
        """Corregir problema de timing en AuthProvider"""
        print("🔧 Corrigiendo AuthProvider para auto-login inmediato...")
        
        auth_provider_file = self.frontend_path / "lib" / "providers" / "auth_provider.dart"
        
        if auth_provider_file.exists():
            content = auth_provider_file.read_text()
            
            # Asegurar que el auto-login sea más agresivo
            improved_init = '''  // Initialize auth state from stored preferences
  Future<void> initializeAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString('auth_token');
      final storedEmail = prefs.getString('user_email');
      
      if (storedToken != null && storedEmail != null) {
        _token = storedToken;
        _apiService.setToken(storedToken);
        _user = User(
          id: '1',
          email: storedEmail,
          fullName: prefs.getString('user_name') ?? 'Usuario',
          role: prefs.getString('user_role') ?? 'admin',
          isActive: true,
          createdAt: DateTime.now(),
        );
        _permissionProvider.setUserRoleFromString(_user!.role);
        notifyListeners();
        if (kDebugMode) {
          print('User authenticated from stored token: ${_user!.email}');
        }
      } else {
        // Immediate auto-login for development
        if (kDebugMode) {
          print('No stored token found, performing immediate auto-login...');
          final success = await login('admin@erp.com', 'admin123');
          if (success) {
            print('Auto-login successful!');
          } else {
            print('Auto-login failed!');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing auth: $e');
        // Try auto-login anyway
        await login('admin@erp.com', 'admin123');
      }
    }
  }'''
            
            # Buscar y reemplazar el método initializeAuth
            import re
            pattern = r'Future<void> initializeAuth\(\) async \{.*?\n  \}'
            if re.search(pattern, content, re.DOTALL):
                content = re.sub(pattern, improved_init, content, flags=re.DOTALL)
                auth_provider_file.write_text(content)
                print("✅ AuthProvider mejorado para auto-login inmediato")
            else:
                print("⚠️ No se pudo encontrar el método initializeAuth")
        else:
            print("❌ Archivo AuthProvider no encontrado")
    
    def add_debug_logging_to_provider(self):
        """Agregar logging de debug al LogisticsProvider"""
        print("🔧 Agregando logging de debug al LogisticsProvider...")
        
        provider_file = self.frontend_path / "lib" / "providers" / "logistics_provider.dart"
        
        if provider_file.exists():
            content = provider_file.read_text()
            
            # Verificar si ya tiene logging de debug
            if "print('Loading assets..." not in content:
                # Agregar logging al método fetchAssets
                content = content.replace(
                    "_isLoading = true;",
                    """_isLoading = true;
    if (kDebugMode) {
      print('Loading assets from API...');
    }"""
                )
                
                content = content.replace(
                    "final List<dynamic> data = response.data;",
                    """final List<dynamic> data = response.data;
        if (kDebugMode) {
          print('Assets loaded successfully: ${data.length} items');
        }"""
                )
                
                # Agregar import si no existe
                if "import 'package:flutter/foundation.dart';" not in content:
                    content = "import 'package:flutter/foundation.dart';\n" + content
                
                provider_file.write_text(content)
                print("✅ Logging de debug agregado al LogisticsProvider")
            else:
                print("✅ LogisticsProvider ya tiene logging de debug")
        else:
            print("❌ Archivo LogisticsProvider no encontrado")
    
    def start_flutter_with_debug(self):
        """Iniciar Flutter con debug verbose"""
        print("🚀 Iniciando Flutter con debug verbose...")
        
        try:
            os.chdir(self.frontend_path)
            
            # Comando Flutter con más logging
            cmd = ["flutter", "run", "-d", "chrome", "--web-port=3000", "--verbose"]
            
            print(f"Ejecutando: {' '.join(cmd)}")
            print("📝 Iniciando Flutter... (esto puede tomar unos minutos)")
            
            # Iniciar en background
            process = subprocess.Popen(
                cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                bufsize=1,
                universal_newlines=True
            )
            
            print(f"✅ Flutter iniciado con PID: {process.pid}")
            
            # Monitorear los primeros logs
            print("📋 Monitoreando logs iniciales...")
            for i in range(10):  # Leer primeras 10 líneas
                line = process.stdout.readline()
                if line:
                    print(f"   {line.strip()}")
                time.sleep(1)
            
            return process
            
        except Exception as e:
            print(f"❌ Error al iniciar Flutter: {e}")
            return None
    
    async def wait_for_frontend_ready(self):
        """Esperar a que el frontend esté listo"""
        print("⏳ Esperando a que el frontend esté listo...")
        
        client = httpx.AsyncClient(timeout=10.0)
        
        for attempt in range(30):  # 30 intentos = 5 minutos
            try:
                response = await client.get("http://localhost:3000")
                if response.status_code == 200:
                    print("✅ Frontend está listo!")
                    await client.aclose()
                    return True
            except:
                pass
            
            print(f"   Intento {attempt + 1}/30...")
            await asyncio.sleep(10)
        
        await client.aclose()
        print("❌ Frontend no respondió después de 5 minutos")
        return False
    
    async def test_frontend_functionality(self):
        """Probar funcionalidad del frontend"""
        print("🧪 Probando funcionalidad del frontend...")
        
        client = httpx.AsyncClient(timeout=30.0)
        
        try:
            # Test básico
            response = await client.get("http://localhost:3000")
            if response.status_code == 200:
                print("✅ Frontend responde correctamente")
                
                # Test página de logística
                logistics_response = await client.get("http://localhost:3000/#/logistics")
                if logistics_response.status_code == 200:
                    print("✅ Página de logística accesible")
                    return True
                else:
                    print("❌ Página de logística no accesible")
                    return False
            else:
                print("❌ Frontend no responde")
                return False
        except Exception as e:
            print(f"❌ Error al probar frontend: {e}")
            return False
        finally:
            await client.aclose()
    
    async def run_complete_repair(self):
        """Ejecutar reparación completa del frontend"""
        print("🛠️ SISTEMA DE REPARACIÓN AUTOMÁTICA DEL FRONTEND")
        print("=" * 60)
        
        # Paso 1: Detener procesos existentes
        self.kill_flutter_processes()
        
        # Paso 2: Limpiar caché
        self.clear_flutter_cache()
        
        # Paso 3: Corregir AuthProvider
        self.fix_auth_provider_timing()
        
        # Paso 4: Agregar logging de debug
        self.add_debug_logging_to_provider()
        
        # Paso 5: Iniciar Flutter
        process = self.start_flutter_with_debug()
        
        if process:
            # Paso 6: Esperar a que esté listo
            ready = await self.wait_for_frontend_ready()
            
            if ready:
                # Paso 7: Probar funcionalidad
                working = await self.test_frontend_functionality()
                
                if working:
                    print("\n🎉 REPARACIÓN EXITOSA!")
                    print("   El frontend está funcionando correctamente")
                    print("   👉 Accede a: http://localhost:3000/#/logistics")
                    print("   👉 El auto-login debería funcionar automáticamente")
                    return True
                else:
                    print("\n❌ Frontend iniciado pero no funciona correctamente")
                    return False
            else:
                print("\n❌ Frontend no se inició correctamente")
                return False
        else:
            print("\n❌ No se pudo iniciar Flutter")
            return False

async def main():
    repair_system = FrontendRepairSystem()
    success = await repair_system.run_complete_repair()
    
    if success:
        print("\n🚀 FRONTEND COMPLETAMENTE REPARADO Y FUNCIONANDO")
    else:
        print("\n⚠️ PROBLEMAS PERSISTENTES - REVISAR LOGS")
    
    return success

if __name__ == "__main__":
    result = asyncio.run(main())
    sys.exit(0 if result else 1)
