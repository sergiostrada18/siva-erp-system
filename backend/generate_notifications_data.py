"""
📋 REF: API_INTEGRATION_GUIDE.md - Notifications Module Test Data Generation
⚠️  CRÍTICO: Script para generar datos de prueba del módulo de notificaciones
"""
import asyncio
from datetime import datetime, timedelta
from beanie import init_beanie
from motor.motor_asyncio import AsyncIOMotorClient
import random

# Importar los modelos
from app.models.notification import Notification, NotificationType, NotificationPriority
from app.models.employee import Employee
from app.models.user import User

# Configuración de la base de datos
DATABASE_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_db"

async def init_database():
    """Inicializar la conexión a la base de datos"""
    client = AsyncIOMotorClient(DATABASE_URL)
    database = client[DATABASE_NAME]
    
    await init_beanie(
        database=database,
        document_models=[Notification, Employee, User]
    )

async def create_notifications_test_data():
    """Crear datos de prueba para el módulo de notificaciones"""
    
    print("🚀 Creando datos de prueba para Notificaciones...")
    
    # Limpiar datos existentes
    await Notification.delete_all()
    print("✅ Datos de notificaciones existentes eliminados")
    
    # Obtener empleados existentes
    employees = await Employee.find_all().to_list()
    if not employees:
        print("❌ No se encontraron empleados. Ejecutar primero el script de empleados.")
        return
    
    # Plantillas de notificaciones por módulo
    notification_templates = {
        "IT": [
            {"title": "Nuevo activo asignado", "message": "Se le ha asignado un nuevo activo IT: {asset_name}"},
            {"title": "Mantenimiento programado", "message": "Su equipo {asset_name} tiene mantenimiento programado para {date}"},
            {"title": "Ticket resuelto", "message": "Su ticket #{ticket_number} ha sido resuelto"},
            {"title": "Actualización de software", "message": "Se requiere actualización de software en su equipo"},
            {"title": "Caducidad de garantía", "message": "La garantía de su equipo {asset_name} caduca en {days} días"}
        ],
        "HR": [
            {"title": "Evaluación de desempeño", "message": "Su evaluación de desempeño está programada para {date}"},
            {"title": "Vacaciones aprobadas", "message": "Sus vacaciones del {start_date} al {end_date} han sido aprobadas"},
            {"title": "Capacitación programada", "message": "Tiene una capacitación programada: {training_name}"},
            {"title": "Actualización de perfil", "message": "Por favor actualice su información de perfil"},
            {"title": "Reunión departamental", "message": "Reunión departamental programada para {date}"}
        ],
        "Finance": [
            {"title": "Factura pendiente", "message": "Factura #{invoice_number} pendiente de aprobación"},
            {"title": "Pago procesado", "message": "Su pago de {amount} ha sido procesado"},
            {"title": "Presupuesto actualizado", "message": "El presupuesto de {department} ha sido actualizado"},
            {"title": "Reporte mensual", "message": "Reporte financiero mensual disponible"},
            {"title": "Aprobación requerida", "message": "Se requiere su aprobación para {item}"}
        ],
        "Logistics": [
            {"title": "Mantenimiento vehículo", "message": "Mantenimiento programado para vehículo {vehicle_id}"},
            {"title": "Combustible registrado", "message": "Registro de combustible completado para {vehicle_id}"},
            {"title": "Inspección pendiente", "message": "Inspección pendiente para {asset_name}"},
            {"title": "Documento vencido", "message": "El documento {document_type} está próximo a vencer"},
            {"title": "Salida de vehículo", "message": "Vehículo {vehicle_id} autorizado para salida"}
        ],
        "Procurement": [
            {"title": "Requisición aprobada", "message": "Requisición #{req_number} ha sido aprobada"},
            {"title": "Cotización recibida", "message": "Nueva cotización recibida para {item}"},
            {"title": "Orden de compra", "message": "Orden de compra #{po_number} generada"},
            {"title": "Proveedor calificado", "message": "Nuevo proveedor {supplier_name} calificado"},
            {"title": "Entrega programada", "message": "Entrega programada para {date}"}
        ],
        "General": [
            {"title": "Bienvenido al sistema", "message": "Bienvenido al sistema ERP. Complete su perfil."},
            {"title": "Cambio de contraseña", "message": "Su contraseña ha sido cambiada exitosamente"},
            {"title": "Sesión iniciada", "message": "Sesión iniciada desde {location}"},
            {"title": "Recordatorio", "message": "Recordatorio: {reminder_text}"},
            {"title": "Mantenimiento del sistema", "message": "Mantenimiento del sistema programado para {date}"}
        ]
    }
    
    # Crear notificaciones de prueba
    notifications_data = []
    
    for i in range(1, 101):  # 100 notificaciones
        employee = random.choice(employees)
        
        # Seleccionar módulo aleatorio
        module = random.choice(list(notification_templates.keys()))
        template = random.choice(notification_templates[module])
        
        # Personalizar el mensaje
        message = template["message"]
        if "{asset_name}" in message:
            message = message.replace("{asset_name}", f"Equipo-{random.randint(1, 100)}")
        if "{date}" in message:
            future_date = datetime.now() + timedelta(days=random.randint(1, 30))
            message = message.replace("{date}", future_date.strftime("%Y-%m-%d"))
        if "{ticket_number}" in message:
            message = message.replace("{ticket_number}", f"TKT{random.randint(1000, 9999)}")
        if "{days}" in message:
            message = message.replace("{days}", str(random.randint(1, 30)))
        if "{start_date}" in message:
            start_date = datetime.now() + timedelta(days=random.randint(1, 60))
            message = message.replace("{start_date}", start_date.strftime("%Y-%m-%d"))
        if "{end_date}" in message:
            end_date = datetime.now() + timedelta(days=random.randint(61, 90))
            message = message.replace("{end_date}", end_date.strftime("%Y-%m-%d"))
        if "{training_name}" in message:
            message = message.replace("{training_name}", f"Capacitación-{random.randint(1, 50)}")
        if "{invoice_number}" in message:
            message = message.replace("{invoice_number}", f"INV{random.randint(1000, 9999)}")
        if "{amount}" in message:
            message = message.replace("{amount}", f"${random.randint(100, 5000)}")
        if "{department}" in message:
            message = message.replace("{department}", employee.department)
        if "{item}" in message:
            message = message.replace("{item}", f"Item-{random.randint(1, 100)}")
        if "{vehicle_id}" in message:
            message = message.replace("{vehicle_id}", f"VEH{random.randint(1, 50):03d}")
        if "{document_type}" in message:
            message = message.replace("{document_type}", random.choice(["Licencia", "Seguro", "Verificación"]))
        if "{req_number}" in message:
            message = message.replace("{req_number}", f"REQ{random.randint(1000, 9999)}")
        if "{po_number}" in message:
            message = message.replace("{po_number}", f"PO{random.randint(1000, 9999)}")
        if "{supplier_name}" in message:
            message = message.replace("{supplier_name}", f"Proveedor-{random.randint(1, 20)}")
        if "{location}" in message:
            message = message.replace("{location}", random.choice(["Oficina", "Hogar", "Sucursal"]))
        if "{reminder_text}" in message:
            message = message.replace("{reminder_text}", "Completar tareas pendientes")
        
        # Determinar prioridad y tipo
        if "urgente" in message.lower() or "caducidad" in message.lower():
            priority = NotificationPriority.HIGH
            notification_type = NotificationType.ALERT
        elif "recordatorio" in message.lower() or "programado" in message.lower():
            priority = NotificationPriority.MEDIUM
            notification_type = NotificationType.REMINDER
        else:
            priority = NotificationPriority.LOW
            notification_type = NotificationType.INFO
        
        # Determinar fechas
        created_at = datetime.now() - timedelta(days=random.randint(0, 30))
        read_at = None
        
        # 60% de notificaciones leídas
        if random.random() < 0.6:
            read_at = created_at + timedelta(hours=random.randint(1, 48))
        
        # Crear la notificación
        notification = Notification(
            title=template["title"],
            message=message,
            type=notification_type,
            priority=priority,
            recipient=employee.employee_id,
            sender="system",
            module=module.lower(),
            created_at=created_at,
            read_at=read_at,
            data={
                "module": module.lower(),
                "action": f"action_{i}",
                "reference_id": f"ref_{random.randint(1000, 9999)}",
                "additional_info": f"Información adicional para notificación {i}"
            }
        )
        
        notifications_data.append(notification)
    
    # Insertar las notificaciones
    await Notification.insert_many(notifications_data)
    print(f"✅ {len(notifications_data)} notificaciones creadas correctamente")
    
    # Mostrar estadísticas
    total_notifications = await Notification.count()
    unread_notifications = await Notification.find({"read_at": None}).count()
    read_notifications = await Notification.find({"read_at": {"$ne": None}}).count()
    
    high_priority = await Notification.find({"priority": NotificationPriority.HIGH}).count()
    medium_priority = await Notification.find({"priority": NotificationPriority.MEDIUM}).count()
    low_priority = await Notification.find({"priority": NotificationPriority.LOW}).count()
    
    print(f"\n📊 Estadísticas de notificaciones:")
    print(f"   Total: {total_notifications}")
    print(f"   No leídas: {unread_notifications}")
    print(f"   Leídas: {read_notifications}")
    print(f"   Prioridad alta: {high_priority}")
    print(f"   Prioridad media: {medium_priority}")
    print(f"   Prioridad baja: {low_priority}")
    
    print("✅ Datos de prueba para Notificaciones creados exitosamente")

async def main():
    """Función principal"""
    await init_database()
    await create_notifications_test_data()

if __name__ == "__main__":
    asyncio.run(main())
