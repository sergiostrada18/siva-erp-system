# 📋 ERP System API & Frontend Integration Guide

## 🎯 Propósito
Esta guía asegura la consistencia entre backend (FastAPI) y frontend (Flutter) del sistema ERP. **DEBE ser consultada antes de implementar nuevas funcionalidades.**

---

## 🗂️ Estructura de Datos y IDs

### ⚠️ REGLA CRÍTICA: Manejo de IDs
**Siempre usar `_id` (ObjectId de MongoDB) para operaciones de backend, NO `employee_id`, `asset_id`, etc.**

```json
// ✅ CORRECTO - Backend response
{
  "_id": "686744c74d02584f84f8eeab",     // <- MongoDB ObjectId
  "employee_id": "EMP001",              // <- Código human-readable
  "full_name": "Juan Pérez"
}

// ✅ CORRECTO - Frontend model mapping
Employee.fromJson(json) {
  id: json['_id'],                      // <- Mapear _id a id
  employeeId: json['employee_id'],      // <- Mapear employee_id a employeeId
}

// ❌ INCORRECTO - Navigation
context.go('/employees/${employee.employeeId}');  // EMP001 - Backend no encuentra

// ✅ CORRECTO - Navigation  
context.go('/employees/${employee.id}');          // 686744c74d02584f84f8eeab - Backend encuentra
```

---

## 🛠️ Convenciones de API

### 1. Estructura Base de Endpoints
```
BASE_URL: http://localhost:8000/api/v1
```

### 2. Autenticación
```http
POST /auth/login
Headers: Content-Type: application/x-www-form-urlencoded
Body: username=admin&password=admin123
Response: {"access_token": "...", "token_type": "bearer"}

Subsequent requests:
Headers: Authorization: Bearer {token}
```

### 3. Módulos y Endpoints

#### 👥 HR (Recursos Humanos)
```http
GET    /hr/employees              # Lista empleados
GET    /hr/employees/{id}         # Detalle empleado (usar _id)
POST   /hr/employees              # Crear empleado
PUT    /hr/employees/{id}         # Actualizar empleado
DELETE /hr/employees/{id}         # Eliminar empleado
```

#### 💻 IT (Tecnología)
```http
GET    /it/assets                 # Lista activos
GET    /it/assets/{id}            # Detalle activo (usar _id)
POST   /it/assets                 # Crear activo
PUT    /it/assets/{id}            # Actualizar activo
DELETE /it/assets/{id}            # Eliminar activo
```

#### 📦 Inventory (Inventario)
```http
GET    /inventory/consumables     # Lista consumibles
GET    /inventory/consumables/{id} # Detalle consumible (usar _id)
POST   /inventory/consumables     # Crear consumible
PUT    /inventory/consumables/{id} # Actualizar consumible
```

#### 🛡️ Custody (Resguardos)
```http
GET    /custody                   # Lista resguardos
GET    /custody/{id}              # Detalle resguardo (usar _id)
POST   /custody                   # Crear resguardo
GET    /custody/employee/{employee_id} # Resguardos por empleado (usar _id del empleado)
```

---

## 📱 Frontend Models & Mapping

### Convención de Mapeo de IDs
```dart
// 📄 REGLA: Siempre mapear _id a id en fromJson
class BaseModel {
  final String id;              // <- MongoDB _id
  final String entityId;        // <- Código human-readable
  
  BaseModel.fromJson(Map<String, dynamic> json) :
    id = json['_id'] ?? json['id'],                    // ✅ CORRECTO
    entityId = json['employee_id'] ?? json['asset_id'] ?? json['entity_specific_id'];
}
```

### Modelos Principales

#### Employee Model
```dart
class Employee {
  final String id;              // MongoDB _id
  final String employeeId;      // EMP001, EMP002, etc.
  final String fullName;
  final String email;
  final String department;
  final String position;
  final String status;          // 'activo', 'inactivo'
}
```

#### Asset Model  
```dart
class Asset {
  final String id;              // MongoDB _id
  final String assetCode;       // AST001, AST002, etc.
  final String name;
  final String type;            // 'computadora', 'camara', etc.
  final String status;          // 'activo', 'mantenimiento', etc.
}
```

#### Consumable Model
```dart
class Consumable {
  final String id;              // MongoDB _id
  final String code;            // CON001, CON002, etc.
  final String name;
  final int quantity;
  final int minStock;
}
```

---

## 🎨 UI/UX Standards

### Paleta de Colores
```dart
// 🎨 COLORES PRINCIPALES - Usar en toda la app
const Color primaryBlue = Color(0xFF3B82F6);      // Azul principal
const Color darkGray = Color(0xFF1E293B);         // Texto principal
const Color mediumGray = Color(0xFF64748B);       // Texto secundario
const Color lightGray = Color(0xFFF8FAFC);        // Fondo
const Color green = Color(0xFF10B981);            // Success/Activo
const Color orange = Color(0xFFF59E0B);           // Warning
const Color red = Color(0xFFEF4444);              // Error/Danger
const Color purple = Color(0xFF8B5CF6);           // Accent
```

### Componentes Standard
```dart
// 📦 CONTAINER STANDARD
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),        // 16px border radius
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),      // Sombra suave
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  ),
  child: Padding(
    padding: const EdgeInsets.all(24),              // 24px padding
    child: // content
  ),
)

// 🔘 BOTÓN STANDARD
ElevatedButton.icon(
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF3B82F6),       // Azul principal
    foregroundColor: Colors.white,
    elevation: 0,                                   // Sin elevación
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),       // 8px para botones
    ),
  ),
  onPressed: () {},
  icon: Icon(Icons.add, size: 20),
  label: Text('Button Text'),
)
```

---

## 🧭 Navigation Patterns

### Rutas Standard
```dart
// 📍 PATRÓN DE RUTAS - Usar consistentemente
/dashboard                           // Dashboard principal
/dashboard/employees                 // Lista empleados
/dashboard/employees/detail/{id}     // Detalle empleado (usar id, no employeeId)
/dashboard/employees/new             // Nuevo empleado
/dashboard/assets                    // Lista activos  
/dashboard/assets/detail/{id}        // Detalle activo (usar id, no assetCode)
/dashboard/inventory                 // Inventario
/dashboard/custody                   // Resguardos
```

### Navigation Helper
```dart
// 🧭 HELPER PARA NAVEGACIÓN CONSISTENTE
class AppNavigation {
  static void toEmployeeDetail(BuildContext context, Employee employee) {
    context.go('/dashboard/employees/detail/${employee.id}');  // ✅ USAR .id
  }
  
  static void toAssetDetail(BuildContext context, Asset asset) {
    context.go('/dashboard/assets/detail/${asset.id}');        // ✅ USAR .id
  }
}
```

---

## 🔧 Development Checklist

### ✅ Antes de implementar nueva funcionalidad:

1. **Backend**:
   - [ ] Endpoint usa `_id` como parámetro para operaciones CRUD
   - [ ] Response incluye tanto `_id` como código human-readable
   - [ ] Autenticación JWT implementada
   - [ ] Validación de datos con Pydantic

2. **Frontend**:
   - [ ] Model mapea `_id` a `id` en `fromJson()`
   - [ ] Navigation usa `object.id` (no `object.entityCode`)
   - [ ] Colores siguen la paleta estándar
   - [ ] Componentes usan estilos standard (sombras, bordes, etc.)

3. **Testing**:
   - [ ] Script de prueba verifica endpoint
   - [ ] Frontend puede navegar correctamente
   - [ ] IDs se mapean correctamente

---

## 📚 Referencias Rápidas

### Comandos de Testing
```bash
# Backend testing
cd backend
python test_api_simple.py              # Test básico API
python test_employee_ids.py            # Test IDs empleados
python test_endpoints.py               # Test completo endpoints

# Frontend testing
cd frontend
flutter analyze                        # Verificar errores
flutter run -d chrome --web-port=3000  # Ejecutar en browser
```

### Archivos Clave
```
backend/
├── app/main.py                        # Entry point API
├── app/api/                           # Endpoints por módulo
├── app/models/                        # Modelos Pydantic
└── app/schemas/                       # Schemas request/response

frontend/
├── lib/models/                        # Modelos Dart
├── lib/services/api_service.dart      # Client API
├── lib/providers/                     # State management
└── lib/screens/                       # UI screens
```

---

## ⚠️ Errores Comunes a Evitar

### 1. ❌ ID Mismatch
```dart
// MALO
context.go('/employees/${employee.employeeId}');  // EMP001 - Backend no encuentra

// BUENO  
context.go('/employees/${employee.id}');          // 686744c74d02584f84f8eeab
```

### 2. ❌ Inconsistent Colors
```dart
// MALO - Colores hardcoded diferentes
backgroundColor: Colors.blue.shade600,
backgroundColor: Color(0xFF1976D2),

// BUENO - Usar paleta estándar
backgroundColor: const Color(0xFF3B82F6),
```

### 3. ❌ Missing Authentication
```dart
// MALO - No headers
await _dio.get('/hr/employees');

// BUENO - Con authorization
await _dio.get('/hr/employees', 
  options: Options(headers: {'Authorization': 'Bearer $token'})
);
```

---

**📌 NOTA IMPORTANTE**: Esta guía DEBE ser actualizada cada vez que se agreguen nuevos módulos, endpoints o convenciones.
