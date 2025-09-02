#!/bin/bash

# Script de validación para frontend-simplified

echo "🔍 Validando Frontend Simplificado..."
echo "================================="

cd frontend-simplified

echo ""
echo "📋 Verificando dependencias..."
flutter pub get

echo ""
echo "🔎 Analizando código..."
flutter analyze --no-fatal-infos

echo ""
echo "🧪 Verificando compilación..."
if flutter build web --quiet; then
    echo "✅ Compilación exitosa"
else
    echo "❌ Error en compilación"
    exit 1
fi

echo ""
echo "📊 Verificando módulos ocultos..."

# Verificar que los módulos estén comentados en dashboard_shell.dart
if grep -q "// NOTE.*hidden in simplified version" lib/screens/dashboard_shell.dart; then
    echo "✅ Módulos correctamente ocultos en dashboard_shell.dart"
else
    echo "⚠️  No se encontraron comentarios de módulos ocultos en dashboard_shell.dart"
fi

# Verificar que los módulos estén comentados en main_layout.dart
if grep -q "// NOTE.*hidden in simplified version" lib/layouts/main_layout.dart; then
    echo "✅ Módulos correctamente ocultos en main_layout.dart"
else
    echo "⚠️  No se encontraron comentarios de módulos ocultos en main_layout.dart"
fi

# Verificar que los accesos rápidos estén actualizados
if grep -q "// NOTE.*hidden in simplified version" lib/screens/dashboard_screen.dart; then
    echo "✅ Accesos rápidos actualizados en dashboard_screen.dart"
else
    echo "⚠️  No se encontraron comentarios de accesos rápidos ocultos"
fi

echo ""
echo "📁 Verificando estructura de archivos..."

# Verificar que los archivos clave existan
files=(
    "lib/layouts/main_layout.dart"
    "lib/screens/dashboard_shell.dart"
    "lib/screens/dashboard_screen.dart"
    "lib/utils/navigation_service.dart"
    "lib/utils/app_router.dart"
    "README_SIMPLIFIED.md"
)

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file existe"
    else
        echo "❌ $file no encontrado"
    fi
done

echo ""
echo "🎯 Módulos Activos (deben estar visibles):"
echo "  - Dashboard"
echo "  - Empleados"
echo "  - Recursos Humanos"
echo "  - Inventario (Activos, Almacén, Resguardos)"
echo "  - Auditoría"
echo "  - Roles y Permisos"
echo "  - Gestión de Usuarios"

echo ""
echo "🚫 Módulos Ocultos (deben estar comentados):"
echo "  - Compras"
echo "  - Construcción"
echo "  - TI"
echo "  - Gestión de TI"
echo "  - Izaje"
echo "  - Reportes"
echo "  - Logística"
echo "  - Mantenimiento"

echo ""
echo "✅ Validación completada!"
echo ""
echo "🚀 Para ejecutar el frontend simplificado:"
echo "   flutter run -d chrome --web-port=3000"
