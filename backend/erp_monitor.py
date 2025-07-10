#!/usr/bin/env python3
"""
Monitor continuo del sistema ERP
Detecta errores en tiempo real y los corrige automáticamente
"""

import time
import threading
import requests
import json
from pathlib import Path
from autonomous_ui_fixer import AutonomousUIFixer
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ERPMonitor:
    def __init__(self):
        self.fixer = AutonomousUIFixer()
        self.monitoring = False
        self.last_check = time.time()
        self.error_count = 0
        self.auto_fix_enabled = True
        
    def check_system_health(self) -> dict:
        """Verifica la salud del sistema"""
        health = {
            "timestamp": time.time(),
            "backend_up": False,
            "frontend_up": False,
            "api_responsive": False,
            "assets_available": False,
            "errors": []
        }
        
        try:
            # Verificar backend
            health["backend_up"] = self.fixer.test_backend_connectivity()
            if not health["backend_up"]:
                health["errors"].append("Backend no responde")
            
            # Verificar frontend
            health["frontend_up"] = self.fixer.test_frontend_connectivity()
            if not health["frontend_up"]:
                health["errors"].append("Frontend no responde")
            
            # Verificar API
            if health["backend_up"]:
                login_ok = self.fixer.test_login_flow()
                if login_ok:
                    assets_test = self.fixer.test_assets_endpoint()
                    health["api_responsive"] = assets_test["success"]
                    health["assets_available"] = assets_test.get("count", 0) > 0
                    health["assets_count"] = assets_test.get("count", 0)
                    
                    if not health["api_responsive"]:
                        health["errors"].append("API no responde correctamente")
                    if not health["assets_available"]:
                        health["errors"].append("No hay assets disponibles")
                else:
                    health["errors"].append("Login flow falla")
            
        except Exception as e:
            health["errors"].append(f"Error en verificación: {e}")
        
        return health
    
    def auto_fix_issues(self, health: dict) -> bool:
        """Corrige automáticamente los problemas detectados"""
        if not self.auto_fix_enabled:
            return False
            
        fixes_applied = 0
        
        try:
            # Si backend no responde, intentar reiniciarlo
            if not health["backend_up"]:
                logger.info("🔧 Auto-fix: Reiniciando backend...")
                if self.fixer.ensure_backend_running():
                    fixes_applied += 1
                    logger.info("✅ Backend reiniciado")
                else:
                    logger.error("❌ No se pudo reiniciar backend")
            
            # Si frontend no responde, intentar reiniciarlo
            if not health["frontend_up"]:
                logger.info("🔧 Auto-fix: Reiniciando frontend...")
                if self.fixer.ensure_frontend_running():
                    fixes_applied += 1
                    logger.info("✅ Frontend reiniciado")
                else:
                    logger.error("❌ No se pudo reiniciar frontend")
            
            # Si no hay assets, crear datos de prueba
            if not health["assets_available"]:
                logger.info("🔧 Auto-fix: Creando datos de prueba...")
                if self.fixer.create_test_data():
                    fixes_applied += 1
                    logger.info("✅ Datos de prueba creados")
                else:
                    logger.error("❌ No se pudieron crear datos de prueba")
            
            # Aplicar correcciones de código
            if fixes_applied > 0:
                logger.info("🔧 Auto-fix: Aplicando correcciones de código...")
                self.fixer.fix_auth_provider()
                self.fixer.fix_logistics_provider()
                self.fixer.fix_api_service()
                fixes_applied += 1
                
            return fixes_applied > 0
            
        except Exception as e:
            logger.error(f"Error en auto-fix: {e}")
            return False
    
    def monitor_cycle(self):
        """Ciclo de monitoreo"""
        while self.monitoring:
            try:
                # Verificar salud del sistema
                health = self.check_system_health()
                
                # Determinar estado
                is_healthy = (
                    health["backend_up"] and 
                    health["frontend_up"] and 
                    health["api_responsive"] and 
                    health["assets_available"]
                )
                
                if is_healthy:
                    if self.error_count > 0:
                        logger.info(f"🎉 Sistema recuperado después de {self.error_count} errores")
                        self.error_count = 0
                    
                    # Log de estado saludable cada 60 segundos
                    if time.time() - self.last_check > 60:
                        logger.info(f"✅ Sistema saludable - {health['assets_count']} assets disponibles")
                        self.last_check = time.time()
                else:
                    self.error_count += 1
                    logger.warning(f"⚠️ Problemas detectados (#{self.error_count}): {health['errors']}")
                    
                    # Intentar auto-fix
                    if self.auto_fix_issues(health):
                        logger.info("🔧 Auto-fix aplicado, re-verificando...")
                        time.sleep(5)  # Esperar un poco antes de re-verificar
                        continue
                    else:
                        logger.error("❌ Auto-fix no pudo resolver los problemas")
                
                # Guardar estado
                self.save_health_report(health)
                
                # Esperar antes del próximo ciclo
                time.sleep(10)
                
            except KeyboardInterrupt:
                logger.info("Monitor detenido por el usuario")
                break
            except Exception as e:
                logger.error(f"Error en ciclo de monitoreo: {e}")
                time.sleep(5)
    
    def save_health_report(self, health: dict):
        """Guarda el reporte de salud"""
        try:
            report_path = Path("health_reports") / f"health_{int(time.time())}.json"
            report_path.parent.mkdir(exist_ok=True)
            
            with open(report_path, 'w') as f:
                json.dump(health, f, indent=2)
                
        except Exception as e:
            logger.error(f"Error guardando reporte: {e}")
    
    def start_monitoring(self):
        """Inicia el monitoreo"""
        if self.monitoring:
            logger.warning("Monitor ya está ejecutándose")
            return
        
        logger.info("🚀 Iniciando monitor continuo del sistema ERP...")
        self.monitoring = True
        
        # Ejecutar verificación inicial completa
        logger.info("Ejecutando verificación inicial...")
        initial_results = self.fixer.run_comprehensive_test()
        
        if initial_results["overall_success"]:
            logger.info("✅ Sistema inicialmente saludable")
        else:
            logger.warning("⚠️ Problemas detectados en verificación inicial")
        
        # Iniciar thread de monitoreo
        monitor_thread = threading.Thread(target=self.monitor_cycle)
        monitor_thread.daemon = True
        monitor_thread.start()
        
        return monitor_thread
    
    def stop_monitoring(self):
        """Detiene el monitoreo"""
        self.monitoring = False
        logger.info("🛑 Monitor detenido")

def main():
    """Función principal"""
    monitor = ERPMonitor()
    
    try:
        # Iniciar monitoreo
        monitor_thread = monitor.start_monitoring()
        
        # Mantener el programa corriendo
        logger.info("Monitor activo. Presiona Ctrl+C para detener.")
        while monitor.monitoring:
            time.sleep(1)
            
    except KeyboardInterrupt:
        logger.info("Deteniendo monitor...")
        monitor.stop_monitoring()
    except Exception as e:
        logger.error(f"Error inesperado: {e}")
    
    logger.info("Monitor finalizado")

if __name__ == "__main__":
    main()
