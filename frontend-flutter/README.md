# SIVA ERP Flutter

Flutter frontend application for the SIVA ERP system built with clean architecture.

## Architecture

This project follows Clean Architecture principles with the following layers:

- **Domain Layer**: Contains business logic, entities, repositories, and use cases
- **Data Layer**: Contains data sources, models, and repository implementations  
- **Presentation Layer**: Contains BLoC, pages, and widgets

## Features

- ✅ Authentication (Login/Logout)
- ✅ Dashboard with navigation
- 🚧 Employee Management (in development)
- 🚧 Asset Management (in development)
- 🚧 Custody Management (in development)
- 🚧 IT Management (in development)
- 🚧 Logistics (in development)
- 🚧 Inventory (in development)
- 🚧 Procurement (in development)

## Getting Started

### Prerequisites

- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Backend API running on `http://localhost:8000`

### Installation

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Generate code:
   ```bash
   flutter packages pub run build_runner build
   ```

3. Run the app:
   ```bash
   flutter run -d web
   ```

## Project Structure

```
lib/
├── core/                   # Core utilities and configurations
│   ├── constants/         # App constants
│   ├── di/               # Dependency injection
│   ├── error/            # Error handling
│   ├── navigation/       # Routing configuration
│   ├── network/          # Network client
│   ├── storage/          # Local storage
│   ├── usecases/         # Base use case interfaces
│   └── utils/            # Utilities and extensions
├── features/             # Feature modules
│   ├── auth/            # Authentication module
│   ├── dashboard/       # Dashboard module
│   ├── employee/        # Employee management
│   ├── asset/           # Asset management
│   ├── custody/         # Custody management
│   ├── it/              # IT management
│   ├── logistics/       # Logistics management
│   ├── inventory/       # Inventory management
│   └── procurement/     # Procurement management
└── shared/              # Shared components and themes
    ├── components/      # Reusable UI components
    └── themes/          # App themes and styles
```

Each feature module follows clean architecture:

```
feature/
├── domain/
│   ├── entities/        # Domain entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business logic use cases
├── data/
│   ├── datasources/     # API and local data sources
│   ├── models/          # Data models
│   └── repositories/    # Repository implementations
└── presentation/
    ├── bloc/            # BLoC state management
    ├── pages/           # UI pages
    └── widgets/         # Feature-specific widgets
```

## State Management

This project uses BLoC (Business Logic Component) pattern for state management:

- **Bloc**: Handles business logic and state transitions
- **Event**: Represents user actions
- **State**: Represents the UI state

## API Integration

The app integrates with the SIVA ERP backend API:

- Base URL: `http://localhost:8000/api/v1`
- Authentication: JWT Bearer tokens
- Network client with interceptors for token management

## Testing

Run tests:
```bash
flutter test
```

## Code Generation

This project uses code generation for:

- JSON serialization/deserialization
- Dependency injection
- API service generation

Run code generation:
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

## Contributing

1. Follow the established clean architecture pattern
2. Use BLoC for state management
3. Write tests for new features
4. Follow Dart/Flutter coding standards
5. Update documentation

## License

Private project - SIVA ERP System