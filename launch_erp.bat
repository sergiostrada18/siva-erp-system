@echo off
echo =====================================
echo    ERP SYSTEM - QUICK LAUNCHER
echo =====================================
echo.

echo Checking if backend is running...
curl -s http://localhost:8000/docs > nul 2>&1
if %errorlevel% == 0 (
    echo ✅ Backend is running at http://localhost:8000
    echo ✅ API Docs: http://localhost:8000/docs
) else (
    echo ❌ Backend not running. Please start it with:
    echo    cd backend
    echo    python -m uvicorn app.main:app --reload
    echo.
)

echo.
echo Checking Flutter installation...
flutter --version > nul 2>&1
if %errorlevel% == 0 (
    echo ✅ Flutter is installed
) else (
    echo ❌ Flutter not found
    goto end
)

echo.
echo Available commands:
echo.
echo [1] Start Backend
echo [2] Start Frontend (Chrome)
echo [3] Build Frontend for Web
echo [4] Test API Endpoints
echo [5] Open API Documentation
echo [6] Exit
echo.

set /p choice=Choose an option (1-6): 

if "%choice%"=="1" (
    cd backend
    python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
) else if "%choice%"=="2" (
    cd frontend
    flutter run -d chrome --web-port=3000
) else if "%choice%"=="3" (
    cd frontend
    flutter build web
    echo.
    echo ✅ Build completed! Serve with:
    echo    cd frontend/build/web
    echo    python -m http.server 3000
) else if "%choice%"=="4" (
    cd backend
    python test_new_endpoints.py
) else if "%choice%"=="5" (
    start http://localhost:8000/docs
) else if "%choice%"=="6" (
    goto end
) else (
    echo Invalid option
)

:end
pause
