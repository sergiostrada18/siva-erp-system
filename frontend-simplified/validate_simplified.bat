@echo off
REM Script de validación para frontend-simplified (Windows)

echo 🔍 Validando Frontend Simplificado...
echo =================================

cd frontend-simplified

echo.
echo 📋 Verificando dependencias...
call flutter pub get

echo.
echo 🔎 Analizando código...
call flutter analyze --no-fatal-infos

echo.
echo 🧪 Verificando compilación...
call flutter build web --quiet
if %ERRORLEVEL% EQU 0 (
    echo ✅ Compilación exitosa
) else (
    echo ❌ Error en compilación
    exit /b 1
)

echo.
echo 📊 Verificando módulos ocultos...

REM Verificar que los módulos estén comentados
findstr /C:"// NOTE.*hidden in simplified version" lib\screens\dashboard_shell.dart >nul
if %ERRORLEVEL% EQU 0 (
    echo ✅ Módulos correctamente ocultos en dashboard_shell.dart
) else (
    echo ⚠️  No se encontraron comentarios de módulos ocultos en dashboard_shell.dart
)

findstr /C:"// NOTE.*hidden in simplified version" lib\layouts\main_layout.dart >nul
if %ERRORLEVEL% EQU 0 (
    echo ✅ Módulos correctamente ocultos en main_layout.dart
) else (
    echo ⚠️  No se encontraron comentarios de módulos ocultos en main_layout.dart
)

findstr /C:"// NOTE.*hidden in simplified version" lib\screens\dashboard_screen.dart >nul
if %ERRORLEVEL% EQU 0 (
    echo ✅ Accesos rápidos actualizados en dashboard_screen.dart
) else (
    echo ⚠️  No se encontraron comentarios de accesos rápidos ocultos
)

echo.
echo 📁 Verificando estructura de archivos...

REM Verificar que los archivos clave existan
set files=lib\layouts\main_layout.dart lib\screens\dashboard_shell.dart lib\screens\dashboard_screen.dart lib\utils\navigation_service.dart lib\utils\app_router.dart README_SIMPLIFIED.md

for %%f in (%files%) do (
    if exist "%%f" (
        echo ✅ %%f existe
    ) else (
        echo ❌ %%f no encontrado
    )
)

echo.
echo 🎯 Módulos Activos (deben estar visibles):
echo   - Dashboard
echo   - Empleados
echo   - Recursos Humanos
echo   - Inventario (Activos, Almacén, Resguardos)
echo   - Auditoría
echo   - Roles y Permisos
echo   - Gestión de Usuarios

echo.
echo 🚫 Módulos Ocultos (deben estar comentados):
echo   - Compras
echo   - Construcción
echo   - TI
echo   - Gestión de TI
echo   - Izaje
echo   - Reportes
echo   - Logística
echo   - Mantenimiento

echo.
echo ✅ Validación completada!
echo.
echo 🚀 Para ejecutar el frontend simplificado:
echo    flutter run -d chrome --web-port=3000

pause
