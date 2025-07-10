# 🧩 ERP Development Standards & Code Conventions

## 📝 Comentarios Estándar en Código

### Backend (Python/FastAPI)

```python
# 📋 REF: API_INTEGRATION_GUIDE.md - Endpoint Standards
# ⚠️  IMPORTANTE: Siempre usar _id para operaciones CRUD
@router.get("/employees/{employee_id}")
async def get_employee(employee_id: str, db: Session = Depends(get_db)):
    """
    🔍 Obtiene detalle de empleado por ID
    📋 REF: API_INTEGRATION_GUIDE.md - HR Endpoints
    
    Args:
        employee_id: MongoDB ObjectId (_id), NO employee_id code
    """
    pass

# 📋 REF: API_INTEGRATION_GUIDE.md - Response Structure  
# ✅ Incluir tanto _id como código human-readable
def serialize_employee(employee):
    return {
        "_id": str(employee.id),          # ← MongoDB ObjectId
        "employee_id": employee.code,     # ← Código EMP001
        "full_name": employee.name,
        # ... otros campos
    }
```

### Frontend (Dart/Flutter)

```dart
// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar entity codes para navegación
class Employee {
  final String id;              // ← MongoDB _id from backend
  final String employeeId;      // ← Human readable code (EMP001)
  
  Employee.fromJson(Map<String, dynamic> json) :
    // 📋 REF: API_INTEGRATION_GUIDE.md - ID Mapping Convention
    id = json['_id'] ?? json['id'],                    // ✅ MongoDB ObjectId
    employeeId = json['employee_id'],                  // ✅ Human code
}

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ✅ SIEMPRE usar .id para navegación, NO .employeeId
void navigateToEmployee(Employee employee) {
  context.go('/dashboard/employees/detail/${employee.id}');  // ✅ CORRECTO
  // context.go('/dashboard/employees/detail/${employee.employeeId}'); // ❌ ERROR
}

// 📋 REF: API_INTEGRATION_GUIDE.md - UI Standards
// 🎨 Usar paleta de colores estándar
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),        // 📋 REF: 16px standard
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),      // 📋 REF: Sombra estándar
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  ),
)
```

## 🏗️ Estructura de Archivos y Naming

### Backend Structure
```
backend/
├── app/
│   ├── api/
│   │   ├── v1/
│   │   │   ├── hr.py              # 👥 HR endpoints
│   │   │   ├── it.py              # 💻 IT endpoints  
│   │   │   ├── inventory.py       # 📦 Inventory endpoints
│   │   │   └── custody.py         # 🛡️ Custody endpoints
│   │   └── deps.py                # Dependencies
│   ├── models/
│   │   ├── employee.py            # 👥 Employee model
│   │   ├── asset.py               # 💻 Asset model
│   │   └── consumable.py          # 📦 Consumable model
│   └── schemas/
│       ├── employee.py            # 👥 Employee schemas
│       └── asset.py               # 💻 Asset schemas
```

### Frontend Structure  
```
frontend/lib/
├── models/
│   ├── employee.dart              # 👥 Employee model
│   ├── asset.dart                 # 💻 Asset model
│   └── consumable.dart            # 📦 Consumable model
├── providers/
│   ├── employee_provider.dart     # 👥 Employee state
│   ├── asset_provider.dart        # 💻 Asset state
│   └── inventory_provider.dart    # 📦 Inventory state
├── services/
│   └── api_service.dart           # 🌐 API client
├── screens/
│   ├── employees_screen.dart      # 👥 Employee list
│   ├── employee_detail_screen.dart # 👥 Employee detail
│   ├── inventory_screen.dart      # 📦 Inventory list
│   └── dashboard_shell.dart       # 🏠 Main layout
└── widgets/
    └── common_widgets.dart        # 🧩 Reusable components
```

## 🔧 Standard Code Templates

### Nuevo Endpoint (Backend)
```python
# 📋 REF: API_INTEGRATION_GUIDE.md - NEW ENDPOINT TEMPLATE
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.deps import get_db, get_current_user

router = APIRouter()

@router.get("/{entity_id}")  
async def get_entity(
    entity_id: str,                    # ⚠️ MongoDB ObjectId, NO code
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """
    🔍 Obtiene detalle de entidad por ID
    📋 REF: API_INTEGRATION_GUIDE.md - [Module] Endpoints
    """
    try:
        # Buscar por ObjectId
        entity = db.query(EntityModel).filter(EntityModel.id == entity_id).first()
        if not entity:
            raise HTTPException(status_code=404, detail="Entity not found")
        
        # 📋 REF: Response structure - incluir _id y código
        return {
            "_id": str(entity.id),
            "entity_code": entity.code,  # Human readable
            # ... otros campos
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

### Nuevo Model (Frontend)
```dart
// 📋 REF: API_INTEGRATION_GUIDE.md - NEW MODEL TEMPLATE
class Entity {
  // 📋 REF: ID Convention - Siempre incluir ambos IDs
  final String id;              // MongoDB _id
  final String entityCode;      // Human readable code
  final String name;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Entity({
    required this.id,
    required this.entityCode,
    required this.name,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Mapping Convention
  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      id: json['_id'] ?? json['id'],                    // ✅ MongoDB ObjectId
      entityCode: json['entity_code'],                  // ✅ Human code  
      name: json['name'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'entity_code': entityCode,
      'name': name,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
```

### Nueva Screen (Frontend)
```dart
// 📋 REF: API_INTEGRATION_GUIDE.md - NEW SCREEN TEMPLATE
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class EntityScreen extends StatefulWidget {
  const EntityScreen({super.key});

  @override
  State<EntityScreen> createState() => _EntityScreenState();
}

class _EntityScreenState extends State<EntityScreen> {
  @override
  void initState() {
    super.initState();
    // 📋 REF: Provider pattern
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EntityProvider>(context, listen: false).fetchEntities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),  // 📋 REF: Standard background
      body: Column(
        children: [
          _buildHeader(),                          // 📋 REF: Standard header
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    // 📋 REF: API_INTEGRATION_GUIDE.md - UI Standards
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          // 📋 REF: Standard icon container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),  // 📋 REF: Primary blue
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.category,                      // Cambiar por icono apropiado
              color: Color(0xFF3B82F6),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // ... resto del header
        ],
      ),
    );
  }

  Widget _buildEntityCard(Entity entity) {
    // 📋 REF: API_INTEGRATION_GUIDE.md - Standard container
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),           // 📋 REF: 16px standard
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),         // 📋 REF: Standard shadow
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // 📋 REF: API_INTEGRATION_GUIDE.md - Navigation usando .id
            context.go('/dashboard/entities/detail/${entity.id}');  // ✅ USAR .id
          },
          child: Padding(
            padding: const EdgeInsets.all(20),             // 📋 REF: 20px padding
            child: // ... contenido
          ),
        ),
      ),
    );
  }
}
```

## 🧪 Testing Standards

### Test Script Template
```python
# 📋 REF: API_INTEGRATION_GUIDE.md - TEST SCRIPT TEMPLATE
import requests
import json

BASE_URL = "http://localhost:8000/api/v1"

def get_auth_token():
    """📋 REF: Authentication pattern"""
    login_data = {"username": "admin", "password": "admin123"}
    response = requests.post(f"{BASE_URL}/auth/login", data=login_data)
    return response.json()["access_token"] if response.status_code == 200 else None

def test_entity_endpoints():
    """🧪 Test entity CRUD operations"""
    token = get_auth_token()
    headers = {"Authorization": f"Bearer {token}"}
    
    # Test GET list
    response = requests.get(f"{BASE_URL}/entities", headers=headers)
    print(f"GET /entities: {response.status_code}")
    
    if response.status_code == 200:
        entities = response.json()
        if entities:
            # Test GET detail - usar _id
            entity_id = entities[0]['_id']                    # ✅ Usar _id
            detail_response = requests.get(f"{BASE_URL}/entities/{entity_id}", headers=headers)
            print(f"GET /entities/{entity_id}: {detail_response.status_code}")

if __name__ == "__main__":
    test_entity_endpoints()
```

---

## 📋 Pre-Implementation Checklist

### ✅ Antes de empezar cualquier feature:

1. **Leer API_INTEGRATION_GUIDE.md**
2. **Verificar convenciones de naming**  
3. **Usar templates estándar**
4. **Comentar código con referencias a guía**
5. **Crear script de testing**
6. **Verificar consistencia de IDs**

### 🔍 Code Review Checklist:

- [ ] Usa `_id` para operaciones backend
- [ ] Frontend mapea `_id` a `id` correctamente  
- [ ] Navegación usa `object.id` no `object.code`
- [ ] Colores siguen paleta estándar
- [ ] Componentes usan estilos estándar
- [ ] Código tiene comentarios con referencias
- [ ] Existe script de testing
- [ ] No hay hardcoded values

---

**📌 IMPORTANTE**: Actualizar esta guía cuando se establezcan nuevas convenciones o patrones.
