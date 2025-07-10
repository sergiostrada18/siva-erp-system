#!/usr/bin/env python3
"""
Lanzador automático del sistema ERP
Inicia todo el sistema y garantiza su funcionamiento
"""

import os
import sys
import time
import subprocess
import signal
from pathlib import Path
import logging
from autonomous_ui_fixer import AutonomousUIFixer
from erp_monitor import ERPMonitor

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ERPLauncher:
    def __init__(self):
        self.project_root = Path("c:/Users/sergio/fastapi-erp")
        self.backend_path = self.project_root / "backend"
        self.frontend_path = self.project_root / "frontend"
        self.processes = []
        self.fixer = AutonomousUIFixer()
        self.monitor = ERPMonitor()
        
    def cleanup_processes(self):
        """Limpia procesos existentes"""
        logger.info("🧹 Limpiando procesos existentes...")
        
        # Matar procesos específicos
        commands = [
            "taskkill /f /im uvicorn.exe",
            "taskkill /f /im python.exe",
            "taskkill /f /im flutter.exe",
            "taskkill /f /im chrome.exe --grep fastapi-erp"
        ]
        
        for cmd in commands:
            try:
                subprocess.run(cmd, shell=True, capture_output=True, timeout=5)
            except:
                pass
        
        time.sleep(2)
        logger.info("✅ Procesos limpiados")
    
    def ensure_dependencies(self):
        """Asegura que las dependencias estén instaladas"""
        logger.info("📦 Verificando dependencias...")
        
        # Backend dependencies
        try:
            subprocess.run(
                ["pip", "install", "-r", "requirements.txt"],
                cwd=str(self.backend_path),
                check=True,
                capture_output=True
            )
            logger.info("✅ Dependencias del backend instaladas")
        except subprocess.CalledProcessError as e:
            logger.error(f"❌ Error instalando dependencias del backend: {e}")
            return False
        
        # Frontend dependencies
        try:
            subprocess.run(
                ["flutter", "clean"],
                cwd=str(self.frontend_path),
                check=True,
                capture_output=True
            )
            subprocess.run(
                ["flutter", "pub", "get"],
                cwd=str(self.frontend_path),
                check=True,
                capture_output=True
            )
            logger.info("✅ Dependencias del frontend instaladas")
        except subprocess.CalledProcessError as e:
            logger.error(f"❌ Error instalando dependencias del frontend: {e}")
            return False
        
        return True
    
    def start_backend(self):
        """Inicia el backend"""
        logger.info("🚀 Iniciando backend...")
        
        try:
            # Iniciar proceso del backend
            backend_cmd = [
                "uvicorn", "app.main:app",
                "--reload",
                "--host", "0.0.0.0",
                "--port", "8000"
            ]
            
            process = subprocess.Popen(
                backend_cmd,
                cwd=str(self.backend_path),
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            
            self.processes.append(("backend", process))
            
            # Esperar a que el backend esté listo
            max_attempts = 30
            for attempt in range(max_attempts):
                if self.fixer.test_backend_connectivity():
                    logger.info("✅ Backend iniciado correctamente")
                    return True
                time.sleep(1)
            
            logger.error("❌ Backend no responde después de 30 segundos")
            return False
            
        except Exception as e:
            logger.error(f"❌ Error iniciando backend: {e}")
            return False
    
    def start_frontend(self):
        """Inicia el frontend"""
        logger.info("🚀 Iniciando frontend...")
        
        try:
            # Iniciar proceso del frontend
            frontend_cmd = [
                "flutter", "run",
                "-d", "chrome",
                "--web-port=3000"
            ]
            
            process = subprocess.Popen(
                frontend_cmd,
                cwd=str(self.frontend_path),
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            
            self.processes.append(("frontend", process))
            
            # Esperar a que el frontend esté listo
            max_attempts = 60
            for attempt in range(max_attempts):
                if self.fixer.test_frontend_connectivity():
                    logger.info("✅ Frontend iniciado correctamente")
                    return True
                time.sleep(2)
            
            logger.error("❌ Frontend no responde después de 120 segundos")
            return False
            
        except Exception as e:
            logger.error(f"❌ Error iniciando frontend: {e}")
            return False
    
    def run_initial_fixes(self):
        """Ejecuta correcciones iniciales"""
        logger.info("🔧 Ejecutando correcciones iniciales...")
        
        # Ejecutar el fixer autónomo
        results = self.fixer.run_comprehensive_test()
        
        if results["overall_success"]:
            logger.info("✅ Sistema funcionando correctamente")
            return True
        else:
            logger.error("❌ Problemas detectados en las correcciones iniciales")
            return False
    
    def start_monitoring(self):
        """Inicia el monitoreo continuo"""
        logger.info("📊 Iniciando monitoreo continuo...")
        
        try:
            monitor_thread = self.monitor.start_monitoring()
            return monitor_thread
        except Exception as e:
            logger.error(f"❌ Error iniciando monitor: {e}")
            return None
    
    def open_browser(self):
        """Abre el navegador"""
        logger.info("🌐 Abriendo navegador...")
        
        try:
            # Abrir el navegador en la URL del frontend
            import webbrowser
            webbrowser.open("http://localhost:3000")
            logger.info("✅ Navegador abierto")
        except Exception as e:
            logger.error(f"❌ Error abriendo navegador: {e}")
    
    def handle_shutdown(self, signum, frame):
        """Maneja el cierre del sistema"""
        logger.info("🛑 Cerrando sistema...")
        
        # Detener monitoreo
        self.monitor.stop_monitoring()
        
        # Terminar procesos
        for name, process in self.processes:
            try:
                process.terminate()
                process.wait(timeout=5)
                logger.info(f"✅ Proceso {name} terminado")
            except:
                try:
                    process.kill()
                    logger.info(f"🔪 Proceso {name} forzado a terminar")
                except:
                    pass
        
        # Limpieza final
        self.cleanup_processes()
        
        logger.info("👋 Sistema cerrado completamente")
        sys.exit(0)
    
    def launch(self):
        """Lanza todo el sistema"""
        logger.info("🚀 INICIANDO SISTEMA ERP COMPLETO...")
        
        # Configurar manejo de señales
        signal.signal(signal.SIGINT, self.handle_shutdown)
        signal.signal(signal.SIGTERM, self.handle_shutdown)
        
        try:
            # 1. Limpiar procesos existentes
            self.cleanup_processes()
            
            # 2. Asegurar dependencias
            if not self.ensure_dependencies():
                logger.error("❌ Falló la instalación de dependencias")
                return False
            
            # 3. Iniciar backend
            if not self.start_backend():
                logger.error("❌ Falló el inicio del backend")
                return False
            
            # 4. Ejecutar correcciones iniciales
            if not self.run_initial_fixes():
                logger.error("❌ Fallaron las correcciones iniciales")
                return False
            
            # 5. Iniciar frontend
            if not self.start_frontend():
                logger.error("❌ Falló el inicio del frontend")
                return False
            
            # 6. Iniciar monitoreo
            monitor_thread = self.start_monitoring()
            if not monitor_thread:
                logger.error("❌ Falló el inicio del monitoreo")
                return False
            
            # 7. Abrir navegador
            self.open_browser()
            
            # 8. Mostrar estado final
            logger.info("🎉 SISTEMA ERP COMPLETAMENTE OPERATIVO")
            logger.info("📱 Frontend: http://localhost:3000")
            logger.info("🔧 Backend: http://localhost:8000")
            logger.info("📊 Monitoreo: ACTIVO")
            logger.info("🛑 Presiona Ctrl+C para detener el sistema")
            
            # Mantener el sistema corriendo
            try:
                while True:
                    time.sleep(1)
            except KeyboardInterrupt:
                self.handle_shutdown(signal.SIGINT, None)
            
            return True
            
        except Exception as e:
            logger.error(f"❌ Error inesperado: {e}")
            return False

def main():
    """Función principal"""
    launcher = ERPLauncher()
    
    try:
        success = launcher.launch()
        return 0 if success else 1
    except Exception as e:
        logger.error(f"Error crítico: {e}")
        return 1

if __name__ == "__main__":
    sys.exit(main())
