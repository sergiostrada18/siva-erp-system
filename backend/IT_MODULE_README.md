# Módulo de TI - Sistema ERP

## Descripción General

El módulo de TI es una extensión especializada del sistema ERP que proporciona funcionalidades completas para la gestión de activos tecnológicos, tickets de soporte, mantenimientos y monitoreo de dispositivos de red.

## Características Principales

### 🖥️ Gestión de Activos de TI
- **Tipos de activos soportados:**
  - Cámaras (analógicas e IP)
  - Computadoras y laptops
  - Impresoras (laser, inkjet, térmica)
  - Dispositivos de red (routers, switches, firewalls, access points)
  - Monitores y TVs
  - Periféricos (teclados, mouse, etc.)
  - Componentes (RAM, procesadores, fuentes de poder)
  - Dispositivos USB y almacenamiento

- **Funcionalidades:**
  - Registro completo con especificaciones técnicas
  - Control de ubicación y asignación
  - Seguimiento de garantías y fechas de compra
  - Estados de activo (activo, mantenimiento, dañado, retirado)
  - Historial de cambios con auditoría

### 🎫 Sistema de Tickets ITIL
- **Gestión de tickets de soporte:**
  - Creación y asignación de tickets
  - Priorización (baja, media, alta, crítica)
  - Categorización por tipo de problema
  - Seguimiento de tiempos (estimado vs real)
  - Estados del ticket (abierto, en progreso, pendiente, cerrado)
  - Notas de resolución y documentación

- **Flujo de trabajo:**
  - Asignación automática o manual
  - Escalación basada en prioridad
  - Notificaciones de estado
  - Métricas de tiempo de resolución

### 🔧 Mantenimientos Preventivos y Correctivos
- **Programación de mantenimientos:**
  - Mantenimientos preventivos programados
  - Mantenimientos correctivos bajo demanda
  - Asignación de técnicos
  - Estimación de costos y tiempo
  - Control de partes y materiales necesarios

- **Seguimiento:**
  - Estados (programado, en progreso, completado)
  - Documentación de actividades realizadas
  - Costos reales vs estimados
  - Historial completo por activo

### 📦 Gestión de Consumibles
- **Inventario de consumibles:**
  - Toners, cartuchos de tinta
  - Componentes de repuesto
  - Cables y conectores
  - Materiales de limpieza y mantenimiento

- **Control de stock:**
  - Puntos de reorden automáticos
  - Alertas de stock bajo
  - Movimientos de entrada/salida
  - Compatibilidad con activos específicos
  - Historial de consumo

### 📡 Monitoreo de Red y Dispositivos
- **Monitoreo de cámaras IP:**
  - Ping automático para verificar conectividad
  - Estado en tiempo real (online/offline)
  - Tiempo de respuesta
  - Alertas de dispositivos desconectados

- **Escaneo de red:**
  - Descubrimiento automático de dispositivos
  - Mapeo de direcciones IP
  - Identificación de activos registrados
  - Detección de dispositivos nuevos

- **Dashboard de monitoreo:**
  - Vista consolidada del estado de la red
  - Métricas de disponibilidad
  - Alertas y notificaciones
  - Tendencias históricas

## Estructura del Backend

### Modelos de Datos

```
backend/app/models/
├── it_asset.py          # Activos de TI con especificaciones técnicas
├── it_ticket.py         # Tickets de soporte ITIL
├── it_maintenance.py    # Mantenimientos programados
└── it_consumable.py     # Consumibles e inventario
```

### API Endpoints

```
/api/v1/it/
├── assets/              # Gestión de activos
│   ├── GET /           # Listar activos con filtros
│   ├── POST /          # Crear nuevo activo
│   ├── GET /{id}       # Obtener activo específico
│   ├── PUT /{id}       # Actualizar activo
│   └── DELETE /{id}    # Eliminar activo
│
├── tickets/            # Gestión de tickets
│   ├── GET /           # Listar tickets con filtros
│   ├── POST /          # Crear nuevo ticket
│   ├── GET /{id}       # Obtener ticket específico
│   ├── PUT /{id}       # Actualizar ticket
│   ├── POST /{id}/assign    # Asignar ticket
│   ├── POST /{id}/close     # Cerrar ticket
│   └── DELETE /{id}    # Eliminar ticket
│
├── maintenance/        # Gestión de mantenimientos
│   ├── GET /           # Listar mantenimientos
│   ├── POST /          # Crear mantenimiento
│   ├── GET /schedule   # Cronograma de mantenimientos
│   ├── GET /{id}       # Obtener mantenimiento específico
│   ├── PUT /{id}       # Actualizar mantenimiento
│   ├── POST /{id}/start     # Iniciar mantenimiento
│   ├── POST /{id}/complete  # Completar mantenimiento
│   └── DELETE /{id}    # Cancelar mantenimiento
│
├── consumables/        # Gestión de consumibles
│   ├── GET /           # Listar consumibles
│   ├── POST /          # Crear consumible
│   ├── GET /low-stock  # Consumibles con stock bajo
│   ├── GET /{id}       # Obtener consumible específico
│   ├── PUT /{id}       # Actualizar consumible
│   ├── POST /{id}/stock/movement  # Registrar movimiento de stock
│   ├── GET /{id}/stock/history    # Historial de movimientos
│   └── DELETE /{id}    # Eliminar consumible
│
├── monitoring/         # Monitoreo de dispositivos
│   ├── GET /cameras/status       # Estado de todas las cámaras
│   ├── POST /cameras/{id}/ping   # Ping a cámara específica
│   ├── GET /cameras/offline      # Cámaras desconectadas
│   ├── POST /network/scan        # Escanear rango de red
│   ├── POST /devices/bulk-ping   # Ping masivo a dispositivos
│   └── GET /dashboard           # Dashboard de monitoreo
│
└── dashboard/          # Dashboard y estadísticas
    ├── GET /stats      # Estadísticas principales
    ├── GET /overview   # Vista general completa
    └── GET /quick-actions  # Acciones rápidas disponibles
```

### Schemas y Validación

```
backend/app/schemas/it_schemas.py
├── ITAssetCreate/Update/Response    # Schemas para activos
├── ITTicketCreate/Update/Response   # Schemas para tickets
├── ITMaintenanceCreate/Update/Response  # Schemas para mantenimientos
├── ITConsumableCreate/Update/Response   # Schemas para consumibles
├── StockMovementCreate/Response     # Schemas para movimientos de stock
├── CameraStatusResponse             # Schemas para monitoreo
└── ITDashboardStats                 # Schemas para dashboard
```

## Auditoría y Logs

Todas las operaciones del módulo de TI generan logs de auditoría estandarizados:

- **Acciones registradas:**
  - Creación, modificación y eliminación de activos
  - Gestión de tickets (creación, asignación, cierre)
  - Programación y ejecución de mantenimientos
  - Movimientos de stock de consumibles
  - Cambios de configuración

- **Información capturada:**
  - Usuario que realizó la acción
  - Timestamp de la operación
  - Detalles específicos de la acción
  - Estados antes y después de cambios

## Configuración y Despliegue

### Dependencias

```python
# Agregar a requirements.txt
beanie>=1.18.0          # ODM para MongoDB
motor>=3.1.0            # Driver asíncrono de MongoDB
aiohttp>=3.8.0          # Cliente HTTP para ping y monitoreo
asyncio-timeout>=4.0.0  # Timeouts para operaciones asíncronas
```

### Variables de Entorno

```bash
# Configuración del módulo de TI
IT_MODULE_ENABLED=true
IT_MONITORING_INTERVAL=300  # Intervalo de monitoreo en segundos
IT_PING_TIMEOUT=5          # Timeout para ping en segundos
IT_MAX_CONCURRENT_PINGS=20 # Máximo pings concurrentes
```

### Inicialización de Base de Datos

```python
# Agregar a app/db/base.py
from app.models.it_asset import ITAsset
from app.models.it_ticket import ITTicket
from app.models.it_maintenance import ITMaintenance
from app.models.it_consumable import ITConsumable, StockMovement

# Los modelos se registrarán automáticamente con Beanie
```

## Pruebas

### Ejecutar Pruebas del Módulo

```bash
# Desde el directorio backend/
python test_it_module.py
```

### Pruebas Unitarias

```bash
# Ejecutar pruebas específicas del módulo IT
pytest tests/test_it_module.py -v
```

## Uso y Ejemplos

### Ejemplo: Crear un Activo de Cámara IP

```python
camera_data = {
    "asset_code": "CAM-001",
    "name": "Cámara Entrada Principal",
    "asset_type": "camara",
    "location": "Entrada Principal",
    "manufacturer": "Hikvision",
    "model": "DS-2CD2185FWD-I",
    "camera_specs": {
        "camera_type": "IP",
        "ip_address": "192.168.1.100",
        "serial_number": "ABC123456",
        "resolution": "8MP",
        "has_microphone": True,
        "is_ptz": False
    }
}
```

### Ejemplo: Crear un Ticket de Soporte

```python
ticket_data = {
    "title": "Impresora no funciona",
    "description": "La impresora del área contable no responde",
    "priority": "alta",
    "category": "Hardware",
    "subcategory": "Impresora",
    "location": "Área Contable",
    "requester_info": {
        "name": "María García",
        "email": "maria.garcia@empresa.com",
        "phone": "555-1234"
    }
}
```

### Ejemplo: Programar Mantenimiento

```python
maintenance_data = {
    "asset_id": "67890abcdef...",
    "maintenance_type": "Preventivo",
    "description": "Limpieza de lentes y verificación de conectividad",
    "scheduled_date": "2024-01-15T10:00:00Z",
    "estimated_hours": 1.0,
    "priority": "media"
}
```

## Roadmap y Futuras Mejoras

### Próximas Características
- [ ] Integración con sistemas de monitoreo externos (SNMP)
- [ ] Generación automática de reportes en PDF
- [ ] Notificaciones push y email automáticas
- [ ] API para integración con sistemas de terceros
- [ ] Dashboard móvil para técnicos de campo
- [ ] Gestión de contratos y licencias de software
- [ ] Métricas avanzadas y analytics
- [ ] Integración con sistemas de backup y recuperación

### Optimizaciones Técnicas
- [ ] Cache Redis para mejorar rendimiento
- [ ] Compresión de datos para transferencias grandes
- [ ] Optimización de consultas de base de datos
- [ ] Implementación de workers para tareas pesadas
- [ ] Mejora en el manejo de errores y logging

## Soporte y Contribución

Para reportar bugs, solicitar características o contribuir al desarrollo:

1. Crear un issue en el repositorio del proyecto
2. Seguir las guías de contribución del proyecto principal
3. Asegurarse de que las pruebas pasen antes de enviar PRs
4. Documentar nuevas características apropiadamente

## Licencia

Este módulo es parte del sistema ERP y está sujeto a la misma licencia del proyecto principal.
