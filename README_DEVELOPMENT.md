# 📚 ERP System Documentation & Development Guide

## 🎯 Objetivo
Esta documentación asegura la **consistencia y calidad** del desarrollo del sistema ERP, evitando problemas de integración entre frontend y backend.

---

## 📋 Documentos Principales

### 1. 🗂️ [API_INTEGRATION_GUIDE.md](./API_INTEGRATION_GUIDE.md)
**📌 LEER ANTES DE IMPLEMENTAR CUALQUIER FUNCIONALIDAD**

- ✅ Convenciones de IDs y mapeo de datos
- ✅ Estructura de endpoints y autenticación  
- ✅ Modelos y patrones de navegación
- ✅ Paleta de colores y estándares UI
- ✅ Checklist de desarrollo

### 2. 🧩 [DEVELOPMENT_STANDARDS.md](./DEVELOPMENT_STANDARDS.md) 
**📌 TEMPLATES Y CONVENCIONES DE CÓDIGO**

- ✅ Comentarios estándar en código
- ✅ Templates para nuevos endpoints, modelos y screens
- ✅ Estructura de archivos y naming
- ✅ Patrones de testing

### 3. 🔍 [validate_conventions.py](./validate_conventions.py)
**📌 VALIDADOR AUTOMÁTICO**

- ✅ Verifica que el código siga las convenciones
- ✅ Detecta navegación incorrecta con IDs
- ✅ Valida uso de colores estándar
- ✅ Ejecutar antes de commits importantes

---

## 🚀 Workflow de Desarrollo

### Para Implementar Nueva Funcionalidad:

1. **📖 Leer Documentación**
   ```bash
   # Revisar convenciones
   cat API_INTEGRATION_GUIDE.md
   cat DEVELOPMENT_STANDARDS.md
   ```

2. **🧩 Usar Templates**
   - Backend: Copiar template de endpoint
   - Frontend: Copiar template de model/screen  
   - Agregar comentarios de referencia

3. **🧪 Crear Tests**
   ```bash
   # Crear script de prueba
   cp backend/test_employee_ids.py backend/test_nueva_funcionalidad.py
   # Modificar para nueva funcionalidad
   ```

4. **🔍 Validar Convenciones**
   ```bash
   python validate_conventions.py
   ```

5. **✅ Verificar Funcionamiento**
   ```bash
   # Backend
   cd backend && python test_nueva_funcionalidad.py
   
   # Frontend  
   cd frontend && flutter analyze
   cd frontend && flutter run -d chrome
   ```

---

## ⚠️ Reglas Críticas (NUNCA Romper)

### 🆔 Manejo de IDs
```javascript
// ❌ MALO - Backend no encuentra
employee.employeeId  // "EMP001"
asset.assetCode      // "AST001"  

// ✅ BUENO - Backend encuentra
employee.id          // "686744c74d02584f84f8eeab"
asset.id            // "686744c74d02584f84f8eeac"
```

### 🎨 Colores Standard
```dart
// ❌ MALO - Inconsistente
Colors.blue.shade600
Color(0xFF1976D2)

// ✅ BUENO - Paleta estándar
const Color(0xFF3B82F6)  // Primary blue
const Color(0xFF1E293B)  // Dark gray
```

### 🧭 Navegación
```dart
// ❌ MALO - 404 Error
context.go('/employees/${employee.employeeId}');

// ✅ BUENO - Funciona
context.go('/employees/${employee.id}');
```

---

## 🔧 Comandos Útiles

### Backend Testing
```bash
cd backend

# Test básico API
python test_api_simple.py

# Test IDs específicos
python test_employee_ids.py

# Test endpoints completos  
python test_endpoints.py

# Crear datos de prueba
python create_test_data.py
```

### Frontend Development
```bash
cd frontend

# Verificar errores
flutter analyze

# Ejecutar app
flutter run -d chrome --web-port=3000

# Hot reload en desarrollo
flutter run -d chrome --hot
```

### Validation & Quality
```bash
# Validar convenciones
python validate_conventions.py

# Verificar backend activo
curl http://localhost:8000/api/v1/auth/health

# Test conectividad completa
cd backend && python test_api_simple.py
```

---

## 📁 Estructura del Proyecto

```
fastapi-erp/
├── 📋 API_INTEGRATION_GUIDE.md      # ← Guía principal
├── 🧩 DEVELOPMENT_STANDARDS.md      # ← Convenciones código  
├── 🔍 validate_conventions.py       # ← Validador automático
├── 📚 README.md                     # ← Este archivo
├── backend/
│   ├── app/
│   │   ├── api/v1/                  # Endpoints por módulo
│   │   ├── models/                  # Modelos SQLAlchemy
│   │   └── schemas/                 # Schemas Pydantic
│   ├── test_*.py                    # Scripts de prueba
│   └── requirements.txt
├── frontend/
│   ├── lib/
│   │   ├── models/                  # Modelos Dart
│   │   ├── providers/               # State management
│   │   ├── services/                # API client
│   │   ├── screens/                 # UI screens
│   │   └── widgets/                 # Componentes reutilizables
│   └── pubspec.yaml
```

---

## 🐛 Troubleshooting

### Problema: "Empleado no encontrado"
```bash
# Verificar que backend usa _id correcto
cd backend && python test_employee_ids.py

# Verificar navegación frontend usa .id
grep -r "employee.employeeId" frontend/lib/screens/
```

### Problema: "Unauthorized" en API
```bash
# Verificar autenticación
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin&password=admin123"
```

### Problema: Colores inconsistentes
```bash
# Ejecutar validador
python validate_conventions.py

# Buscar colores no estándar
grep -r "Color(0x" frontend/lib/screens/
```

---

## 🎯 Próximos Pasos

1. **📋 Leer API_INTEGRATION_GUIDE.md**
2. **🧩 Usar templates de DEVELOPMENT_STANDARDS.md**  
3. **🔍 Ejecutar validate_conventions.py**
4. **✅ Implementar nueva funcionalidad siguiendo workflow**

---

## 📞 Referencias Rápidas

- **Guía API**: `API_INTEGRATION_GUIDE.md`
- **Estándares**: `DEVELOPMENT_STANDARDS.md`  
- **Validador**: `python validate_conventions.py`
- **Backend URL**: `http://localhost:8000/api/v1`
- **Frontend URL**: `http://localhost:3000`

---

**⚠️ IMPORTANTE**: Mantener esta documentación actualizada conforme el proyecto evolucione.

---

# 🤖 GitHub Copilot Integration System

## 🎯 Sistema de Validación Automática

Este proyecto incluye un sistema de validación diseñado específicamente para GitHub Copilot que asegura el cumplimiento de estándares y previene errores comunes de integración.

### 🛠️ Herramientas de Validación

#### 1. `copilot_validation_system.py`
**Validador principal que GitHub Copilot debe ejecutar antes de cambios**

```bash
# Ejecutar validación completa
python copilot_validation_system.py

# Códigos de salida:
# 0 = Sin problemas
# 1 = Errores críticos (debe corregir)
# 2 = Advertencias (recomendado corregir)
```

**Validaciones incluidas:**
- ✅ Uso correcto de IDs (`_id` vs códigos human-readable)
- ✅ Patrones de navegación en Flutter
- ✅ Estructura de endpoints de API
- ✅ Estándares de UI (colores, border radius)
- ✅ Referencias a documentación en código
- ✅ Estructura de archivos del proyecto

#### 2. `copilot_commenter.py`
**Inserta comentarios de referencia automáticamente**

```bash
# Agregar comentarios estándar a todos los archivos
python copilot_commenter.py
```

**Tipos de comentarios:**
- `// 📋 REF: API_INTEGRATION_GUIDE.md` - Referencias a guías
- `// ⚠️  CRÍTICO: ...` - Puntos importantes a recordar
- `// ✅ CORRECTO: ...` - Ejemplos de buenas prácticas

#### 3. `copilot_templates.py`
**Plantillas de código para nuevas funcionalidades**

```python
from copilot_templates import generate_model_code

# Generar código para nuevo módulo
code = generate_model_code("customer", "CRM")
print(code["dart_model"])     # Modelo Flutter
print(code["python_endpoint"]) # Endpoint FastAPI
```

### 📋 Checklist de GitHub Copilot

Ver `COPILOT_CHECKLIST.md` para lista completa de verificaciones que GitHub Copilot debe realizar.

**Pre-implementación:**
1. ✅ Leer `API_INTEGRATION_GUIDE.md`
2. ✅ Ejecutar `copilot_validation_system.py`
3. ✅ Verificar estándares de ID
4. ✅ Usar plantillas de `copilot_templates.py`

**Post-implementación:**
1. ✅ Agregar comentarios con `copilot_commenter.py`
2. ✅ Re-ejecutar validaciones
3. ✅ Probar endpoints con `test_api_simple.py`

### 🚨 Señales de Alerta para GitHub Copilot

**Errores críticos que debe detectar:**
- ❌ `employee.employeeId` en navegación (usar `employee.id`)
- ❌ Endpoints sin autenticación
- ❌ Modelos sin mapeo de `_id`
- ❌ Código sin comentarios de referencia

**Advertencias importantes:**
- ⚠️  Colores hardcoded (usar `AppColors`)
- ⚠️  Border radius no estándar (usar 8, 12, 16)
- ⚠️  Archivos críticos sin referencias

### 🔄 Flujo de Trabajo Automático

```bash
# 1. Validar estado actual
python copilot_validation_system.py

# 2. Implementar cambios usando plantillas
python copilot_templates.py

# 3. Agregar comentarios automáticamente  
python copilot_commenter.py

# 4. Validar cambios
python copilot_validation_system.py

# 5. Probar funcionalidad
python backend/test_api_simple.py
```

### 💡 Integración con VS Code

**Para automatizar en VS Code, agregar a `tasks.json`:**

```json
{
  "label": "Copilot: Validar Proyecto",
  "type": "shell", 
  "command": "python",
  "args": ["copilot_validation_system.py"],
  "group": "test"
},
{
  "label": "Copilot: Agregar Comentarios",
  "type": "shell",
  "command": "python", 
  "args": ["copilot_commenter.py"],
  "group": "build"
}
```

---

## 📚 Documentación Relacionada

- `API_INTEGRATION_GUIDE.md` - Convenciones de API e IDs
- `DEVELOPMENT_STANDARDS.md` - Estándares de código y UI
- `COPILOT_CHECKLIST.md` - Lista de verificación completa
- `copilot_templates.py` - Plantillas de código
- `copilot_validation_system.py` - Sistema de validación
- `copilot_commenter.py` - Herramienta de comentarios

**🎯 Objetivo:** Que GitHub Copilot pueda mantener automáticamente la consistencia y calidad del código sin intervención manual.
