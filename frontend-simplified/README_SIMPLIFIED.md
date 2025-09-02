# Frontend Simplificado - Sistema ERP

Esta es una versión simplificada del frontend del sistema ERP que oculta las funcionalidades que aún están en desarrollo.

## Módulos Visibles (Completados)

### ✅ Gestión de Personal
- **Dashboard Principal** - Vista general del sistema
- **Empleados** - Gestión completa de empleados
- **Recursos Humanos** 
  - Nómina Semanal
  - Bonificaciones
  - Horas Extras
  - Préstamos
  - Asistencia

### ✅ Gestión de Recursos
- **Inventario**
  - Activos - Gestión de activos de la empresa
  - Almacén - Control de inventario
  - Resguardos - Asignación de activos a empleados

### ✅ Administración
- **Auditoría** - Logs de auditoría del sistema
- **Roles y Permisos** - Gestión de permisos de usuario
- **Gestión de Usuarios** - Administración de usuarios

## Módulos Ocultos (En Desarrollo)

Los siguientes módulos están comentados en el código pero conservados para desarrollo futuro:

### 🚧 Módulos Ocultos
- **Compras** - Sistema de procurement
- **Construcción** - Módulo de proyectos y construcción
- **TI** - Gestión de tecnología
- **Gestión de TI** - Administración de sistemas IT
- **Izaje** - Calculadora y gestión de equipos de izaje
- **Reportes** - Sistema de reportes avanzados
- **Logística** - Gestión logística completa
- **Mantenimiento** - Gestión de mantenimiento

## Archivos Modificados

### Navegación Principal
- `lib/layouts/main_layout.dart` - Sidebar simplificado
- `lib/screens/dashboard_shell.dart` - Menú lateral principal

### Dashboard
- `lib/screens/dashboard_screen.dart` - Accesos rápidos actualizados

## Cómo Restaurar Módulos

Para habilitar un módulo oculto:

1. Busca los comentarios `// NOTE: [Módulo] hidden in simplified version`
2. Descomenta las secciones relevantes
3. Verifica que las rutas y permisos estén configurados correctamente

## Estructura de Comentarios

```dart
// NOTE: [Módulo] hidden in simplified version
// [Código comentado del módulo]
```

Esta estructura permite identificar fácilmente qué secciones están ocultas y facilita su restauración cuando estén listas para producción.

## Comandos de Desarrollo

```bash
# Ejecutar la versión simplificada
cd frontend-simplified
flutter run -d chrome --web-port=3000

# Verificar código
flutter analyze

# Construir para producción
flutter build web
```

## Notas Técnicas

- Todos los archivos del proyecto se mantienen intactos
- Solo se ocultan elementos de UI mediante comentarios
- Las rutas y funcionalidades siguen disponibles si se acceden directamente
- Para verdadero control de acceso, usar el sistema de permisos integrado
