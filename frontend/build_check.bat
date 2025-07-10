@echo off
echo 🚀 ERP System - Quick Test
echo ============================

echo.
echo 📊 Checking Flutter code...
flutter analyze

echo.
echo 🏗️ Building Flutter web...
flutter build web

echo.
echo ✅ Build complete!
echo.
echo To serve the app:
echo cd build\web
echo python -m http.server 3000
echo.
echo Then open: http://localhost:3000

pause
