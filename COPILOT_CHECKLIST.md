# 🤖 GitHub Copilot Integration Checklist

## 📋 Checklist para GitHub Copilot

### Antes de implementar nueva funcionalidad:

- [ ] **1. Leer documentación obligatoria**
  - [ ] `API_INTEGRATION_GUIDE.md` - Convenciones de API e IDs
  - [ ] `DEVELOPMENT_STANDARDS.md` - Estándares de código
  - [ ] `README_DEVELOPMENT.md` - Flujo de trabajo

- [ ] **2. Ejecutar validaciones automáticas**
  ```bash
  python copilot_validation_system.py
  ```

- [ ] **3. Verificar estándares de ID**
  - [ ] Backend: Usar `_id` (ObjectId) en endpoints CRUD
  - [ ] Frontend: Mapear `_id` a `id` en modelos
  - [ ] Navegación: Usar `.id` NO códigos human-readable

- [ ] **4. Agregar comentarios de referencia**
  ```bash
  python copilot_commenter.py
  ```

### Durante la implementación:

- [ ] **5. Seguir patrones establecidos**
  - [ ] Usar templates de `DEVELOPMENT_STANDARDS.md`
  - [ ] Incluir comentarios `// 📋 REF: API_INTEGRATION_GUIDE.md`
  - [ ] Seguir convenciones de naming

- [ ] **6. Validar cambios**
  - [ ] Ejecutar tests: `python test_api_simple.py`
  - [ ] Verificar navegación funciona correctamente
  - [ ] Comprobar que IDs se mapean correctamente

### Después de la implementación:

- [ ] **7. Validación final**
  ```bash
  python copilot_validation_system.py
  ```

- [ ] **8. Actualizar documentación si es necesario**
  - [ ] Agregar nuevos endpoints a `API_INTEGRATION_GUIDE.md`
  - [ ] Documentar nuevos patrones en `DEVELOPMENT_STANDARDS.md`

### 🚨 Señales de alerta que GitHub Copilot debe detectar:

- ❌ Uso de `employee.employeeId` en navegación
- ❌ Endpoints sin autenticación
- ❌ Modelos sin mapeo de `_id`
- ❌ Código sin comentarios de referencia
- ❌ Colores hardcoded en lugar de `AppColors`
- ❌ Border radius no estándar

### 🤖 Comandos útiles para GitHub Copilot:

```bash
# Validar todo el proyecto
python copilot_validation_system.py

# Agregar comentarios automáticamente
python copilot_commenter.py

# Verificar convenciones (script anterior)
python validate_conventions.py

# Test rápido de conectividad
python backend/test_api_simple.py

# Test específico de empleados
python backend/test_employee_ids.py
```

### 📝 Plantillas de comentarios:

#### Frontend (Dart):
```dart
// 📋 REF: API_INTEGRATION_GUIDE.md - [Sección específica]
// ⚠️  CRÍTICO: [Punto importante a recordar]
```

#### Backend (Python):
```python
# 📋 REF: API_INTEGRATION_GUIDE.md - [Sección específica]  
# ⚠️  IMPORTANTE: [Punto importante a recordar]
```

---

## 🔄 Flujo de trabajo recomendado:

1. **Planificar** → Leer guías
2. **Validar** → Ejecutar `copilot_validation_system.py`
3. **Implementar** → Seguir patrones y templates
4. **Comentar** → Usar `copilot_commenter.py`
5. **Probar** → Ejecutar tests
6. **Validar final** → Re-ejecutar validaciones

---

**💡 Recuerda: Estos scripts están diseñados para ser ejecutados por GitHub Copilot automáticamente para mantener la consistencia del código.**
