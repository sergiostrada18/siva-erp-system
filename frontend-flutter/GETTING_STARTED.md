# Getting Started with SIVA ERP Flutter

## Quick Setup

1. **Navigate to the Flutter project:**
   ```bash
   cd frontend-flutter
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate code:**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Start the backend:**
   Make sure the Python backend is running on `http://localhost:8000`
   ```bash
   cd ../backend
   python -m uvicorn app.main:app --reload
   ```

5. **Run the Flutter app:**
   ```bash
   flutter run -d web
   ```
   Or for mobile:
   ```bash
   flutter run -d android
   # or
   flutter run -d ios
   ```

## Login Credentials

Use any existing user credentials from your backend database, or create a test user using the backend scripts.

Example:
- Email: `admin@empresa.com`
- Password: `password123`

## Features Implemented

✅ **Authentication Module**
- Login/Logout functionality
- JWT token management
- User session persistence

✅ **Dashboard**
- Navigation structure
- User profile menu
- Quick stats display

✅ **Employee Management**
- Employee list with search and filters
- Mock data for demonstration
- CRUD operations UI (connected to backend)

## Architecture

The app follows Clean Architecture with:
- **Domain Layer**: Business logic and entities
- **Data Layer**: API integration and data models
- **Presentation Layer**: UI and state management with BLoC

## Backend Integration

The app connects to the existing SIVA ERP backend:
- Base URL: `http://localhost:8000/api/v1`
- Authentication: JWT Bearer tokens
- All API endpoints from the existing backend are supported

## Development

To add new modules, follow the established pattern in `lib/features/` with the three-layer architecture.

## Troubleshooting

1. **Build errors**: Run `flutter clean && flutter pub get`
2. **Code generation issues**: Run `flutter packages pub run build_runner clean && flutter packages pub run build_runner build`
3. **Network issues**: Ensure backend is running and accessible