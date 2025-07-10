#!/bin/bash
# Script para verificar análisis de Flutter del módulo de construcción
echo "🔍 Verificando compilación del módulo de construcción..."
flutter analyze lib/features/construction --no-fatal-infos --no-fatal-warnings
echo "✅ Verificación completada"
