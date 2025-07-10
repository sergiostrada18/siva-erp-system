# Módulo de Logística y Mantenimiento

## Descripción
El módulo de Logística y Mantenimiento es un sistema completo para gestionar el inventario de activos especializados, su mantenimiento, documentación y seguimiento operativo.

## Funcionalidades Principales

### 1. Gestión de Activos
- **Inventario de Activos**: Registro y control de vehículos, embarcaciones, aires acondicionados, máquinas de soldar y otros equipos especializados
- **Información Detallada**: Especificaciones técnicas, ubicación, asignación y estado
- **Seguimiento Financiero**: Costo de adquisición, proveedor, fecha de compra y valor actual
- **Documentación**: Asociación de documentos legales y técnicos

### 2. Mantenimiento Predictivo y Correctivo
- **Programación de Mantenimientos**: Calendario de mantenimientos preventivos y correctivos
- **Historial de Servicios**: Registro completo de trabajos realizados
- **Alertas Automáticas**: Notificaciones de mantenimientos vencidos o próximos
- **Control de Costos**: Seguimiento de gastos en mantenimiento y repuestos

### 3. Control de Combustible
- **Registro de Cargas**: Seguimiento del consumo de combustible por activo
- **Eficiencia Energética**: Cálculo de rendimiento y consumo por kilómetro
- **Control de Gastos**: Monitoreo de costos de combustible
- **Análisis de Rendimiento**: Reportes de eficiencia por vehículo/equipo

### 4. Gestión de Llantas
- **Inventario de Llantas**: Control de llantas por posición en vehículos
- **Rotación y Cambios**: Historial de cambios y rotaciones
- **Análisis de Desgaste**: Seguimiento del kilometraje y vida útil
- **Optimización de Costos**: Control de gastos en neumáticos

### 5. Documentación Legal
- **Expedientes Digitales**: Almacenamiento de documentos legales y técnicos
- **Control de Vigencias**: Alertas de vencimiento de documentos
- **Gestión de Seguros**: Seguimiento de pólizas y renovaciones
- **Registro Vehicular**: Control de placas, tarjetas de circulación y permisos

## Estructura del Módulo

### Modelos de Datos

#### LogisticsAsset
- **Información básica**: Código, nombre, tipo, estado
- **Especificaciones**: Fabricante, modelo, año, número de serie
- **Ubicación**: Departamento, ubicación física, responsable
- **Mantenimiento**: Fechas de último y próximo mantenimiento
- **Información específica**: Campos especializados por tipo de activo

#### MaintenanceRecord
- **Identificación**: ID único, activo asociado
- **Tipo y estado**: Preventivo, correctivo, emergencia, inspección
- **Fechas**: Programado, inicio, finalización
- **Personal**: Técnico asignado, supervisor
- **Costos**: Estimado, real, partes utilizadas
- **Documentación**: Fotos, facturas, reportes

#### FuelRecord
- **Consumo**: Cantidad, tipo de combustible, costo
- **Ubicación**: Gasolinera, proveedor
- **Conductor**: Responsable del vehículo
- **Kilometraje**: Registro para cálculo de eficiencia
- **Documentación**: Tickets, facturas

#### TireRecord
- **Instalación**: Fecha, kilometraje, posición
- **Especificaciones**: Marca, modelo, medida
- **Costo**: Precio de compra, proveedor
- **Vida útil**: Kilometraje recorrido, motivo de cambio

#### LogisticsDocument
- **Tipo**: Categorización de documentos
- **Archivo**: Ruta, nombre, tamaño
- **Vigencia**: Fecha de emisión y vencimiento
- **Emisor**: Autoridad o entidad emisora

### Esquemas de Validación

#### Esquemas de Creación
- `LogisticsAssetCreate`: Validación para nuevos activos
- `MaintenanceRecordCreate`: Validación para registros de mantenimiento
- `FuelRecordCreate`: Validación para registros de combustible
- `TireRecordCreate`: Validación para registros de llantas
- `LogisticsDocumentCreate`: Validación para documentos

#### Esquemas de Actualización
- `LogisticsAssetUpdate`: Campos modificables en activos
- `MaintenanceRecordUpdate`: Campos modificables en mantenimientos
- `FuelRecordUpdate`: Campos modificables en combustible
- `TireRecordUpdate`: Campos modificables en llantas
- `LogisticsDocumentUpdate`: Campos modificables en documentos

#### Esquemas de Respuesta
- `LogisticsAssetResponse`: Formato de respuesta para activos
- `MaintenanceRecordResponse`: Formato de respuesta para mantenimientos
- `FuelRecordResponse`: Formato de respuesta para combustible
- `TireRecordResponse`: Formato de respuesta para llantas
- `LogisticsDocumentResponse`: Formato de respuesta para documentos

### Endpoints de API

#### Activos de Logística (`/api/v1/logistics/assets/`)
- `GET /`: Listar activos con filtros
- `POST /`: Crear nuevo activo
- `GET /{id}`: Obtener activo específico
- `PUT /{id}`: Actualizar activo
- `DELETE /{id}`: Eliminar activo

#### Mantenimiento (`/api/v1/logistics/maintenance/`)
- `GET /`: Listar mantenimientos con filtros
- `POST /`: Crear registro de mantenimiento
- `GET /{id}`: Obtener mantenimiento específico
- `PUT /{id}`: Actualizar mantenimiento
- `DELETE /{id}`: Eliminar mantenimiento

#### Combustible (`/api/v1/logistics/fuel/`)
- `GET /`: Listar registros de combustible
- `POST /`: Crear registro de combustible
- `GET /{id}`: Obtener registro específico
- `PUT /{id}`: Actualizar registro
- `DELETE /{id}`: Eliminar registro

#### Estadísticas (`/api/v1/logistics/stats/`)
- `GET /`: Obtener estadísticas generales del módulo

#### Alertas (`/api/v1/logistics/alerts/`)
- `GET /`: Obtener alertas de mantenimiento y documentos

### Servicios de Negocio

#### LogisticsService
- **Consultas especializadas**: Filtros por tipo, estado, ubicación
- **Cálculos de eficiencia**: Rendimiento de combustible, costos
- **Alertas automáticas**: Mantenimientos vencidos, documentos por expirar
- **Estadísticas**: Métricas de desempeño y costos
- **Operaciones complejas**: Programación de mantenimientos, actualización de kilometraje

## Tipos de Activos Soportados

### Vehículos
- Camionetas, camiones, automóviles
- Información específica: placas, VIN, motor, transmisión
- Seguimiento: kilometraje, combustible, llantas, seguros

### Embarcaciones
- Lanchas, barcos, yates
- Información específica: eslora, manga, potencia, casco
- Seguimiento: registro marítimo, mantenimiento de motores

### Aires Acondicionados
- Sistemas centrales, splits, ventanas
- Información específica: capacidad BTU, refrigerante, eficiencia
- Seguimiento: mantenimiento de filtros, gas refrigerante

### Máquinas de Soldar
- TIG, MIG, arco eléctrico
- Información específica: corriente, voltaje, tipo de soldadura
- Seguimiento: mantenimiento de electrodos, calibración

### Equipos Especializados
- Generadores, compresores, grúas, montacargas
- Información específica: potencia, capacidad, especificaciones técnicas
- Seguimiento: mantenimiento preventivo, certificaciones

## Flujo de Trabajo

### 1. Registro de Activos
1. **Alta de Activo**: Registro con información básica y técnica
2. **Asignación**: Ubicación, departamento y responsable
3. **Documentación**: Subida de documentos legales y técnicos
4. **Programación**: Configuración de mantenimientos preventivos

### 2. Mantenimiento Preventivo
1. **Programación**: Calendario basado en tiempo o uso
2. **Alertas**: Notificaciones automáticas de vencimiento
3. **Ejecución**: Registro de trabajo realizado y partes utilizadas
4. **Seguimiento**: Actualización de próximas fechas de mantenimiento

### 3. Mantenimiento Correctivo
1. **Reporte**: Notificación de falla o avería
2. **Diagnóstico**: Evaluación del problema
3. **Reparación**: Registro de trabajo y costos
4. **Validación**: Verificación de funcionamiento

### 4. Control de Combustible
1. **Registro**: Carga de combustible con detalles
2. **Seguimiento**: Monitoreo de consumo por activo
3. **Análisis**: Cálculo de eficiencia y rendimiento
4. **Optimización**: Identificación de oportunidades de ahorro

### 5. Gestión de Documentos
1. **Subida**: Digitalización de documentos físicos
2. **Categorización**: Clasificación por tipo y activo
3. **Alertas**: Notificaciones de próximos vencimientos
4. **Renovación**: Seguimiento de trámites de renovación

## Instalación y Configuración

### Requisitos Previos
- Python 3.8+
- MongoDB 4.4+
- FastAPI
- Beanie ODM

### Instalación
```bash
# Instalar dependencias
pip install -r requirements.txt

# Inicializar base de datos
python init_logistics_db.py

# Crear datos de prueba
python create_logistics_test_data.py

# Iniciar servidor
uvicorn app.main:app --reload
```

### Configuración
```python
# Configurar base de datos en app/core/config.py
DATABASE_URL = "mongodb://localhost:27017"
DATABASE_NAME = "erp_database"

# Configurar almacenamiento de archivos
UPLOAD_DIR = "./uploads/logistics/"
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10MB
```

### Pruebas
```bash
# Ejecutar pruebas del módulo
python test_logistics_module.py

# Verificar endpoints
curl -X GET "http://localhost:8000/api/v1/logistics/assets/" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Uso del Módulo

### Ejemplos de API

#### Crear un Vehículo
```json
POST /api/v1/logistics/assets/
{
  "asset_code": "VH-001",
  "name": "Camioneta Ford F-150",
  "asset_type": "vehiculo",
  "manufacturer": "Ford",
  "model": "F-150",
  "year": 2020,
  "status": "activo",
  "location": "Taller Principal",
  "vehicle_info": {
    "plates": "ABC-1234",
    "vin": "1FTFW1ET5DFA12345",
    "engine": "V6 3.5L",
    "fuel_type": "gasolina"
  }
}
```

#### Programar Mantenimiento
```json
POST /api/v1/logistics/maintenance/
{
  "maintenance_id": "MNT-VH-001-001",
  "asset_id": "64f9a1b2c3d4e5f6a7b8c9d0",
  "asset_code": "VH-001",
  "maintenance_type": "preventivo",
  "scheduled_date": "2024-01-15T10:00:00Z",
  "description": "Mantenimiento preventivo de 10,000 km",
  "estimated_cost": 500.0
}
```

#### Registrar Combustible
```json
POST /api/v1/logistics/fuel/
{
  "fuel_id": "FUEL-VH-001-001",
  "asset_id": "64f9a1b2c3d4e5f6a7b8c9d0",
  "asset_code": "VH-001",
  "fuel_type": "gasolina",
  "quantity": 60.0,
  "cost_per_unit": 22.50,
  "total_cost": 1350.0,
  "mileage": 85000,
  "gas_station": "Gasolinera Central"
}
```

## Seguridad

### Autenticación
- JWT tokens para autenticación
- Roles y permisos por usuario
- Auditoría de acciones

### Autorización
- Control de acceso basado en roles
- Permisos específicos por módulo
- Validación de operaciones

### Auditoría
- Log de todas las operaciones
- Seguimiento de cambios
- Identificación de usuario y IP

## Mantenimiento

### Respaldos
- Respaldo automático de base de datos
- Versionado de documentos
- Recuperación de datos

### Monitoreo
- Métricas de rendimiento
- Alertas de sistema
- Logs de errores

### Actualizaciones
- Migraciones de base de datos
- Versionado de API
- Compatibilidad hacia atrás

## Soporte

### Documentación
- API documentation en `/docs`
- Guías de usuario
- Ejemplos de código

### Contacto
- Equipo de desarrollo
- Soporte técnico
- Comunidad de usuarios

---

*Documento actualizado: Enero 2024*
