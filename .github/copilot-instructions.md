<!-- Use this file to provide workspace-specific custom instructions to Copilot. For more details, visit https://code.visualstudio.com/docs/copilot/copilot-customization#_use-a-githubcopilotinstructionsmd-file -->

# SIVA ERP System Development Guidelines

## Project Overview
This is a fullstack Enterprise Resource Planning (ERP) system - **SIVA ERP** with:
- **Backend**: FastAPI with PostgreSQL/MongoDB
- **Frontend**: Flutter (Dart) for Web, Mobile & Desktop
- **Architecture**: Clean Architecture with BLoC pattern and RESTful API
- **Authentication**: JWT-based with role-based access control

## Core Principles (MUST FOLLOW)
- **🎯 SOLID Principles**: Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion
- **✅ Test-Driven Development**: Ensure all changes pass tests in `tests/` directory
- **🚫 No Deprecated Functions**: Always use current, non-deprecated APIs and methods
- **🏗️ Clean Architecture**: Maintain separation of concerns between domain, data, and presentation layers
- **📱 Responsive Design**: Support web, mobile, and desktop platforms

## Code Standards

### Backend (Python/FastAPI)
- **Type Safety**: Use type hints for ALL function parameters, return values, and variables
- **Code Style**: Follow PEP 8 strictly, use Black formatter, isort for imports
- **Architecture**: Implement Clean Architecture with domain/data/presentation layers
- **Database**: Use SQLAlchemy ORM with Alembic migrations, follow repository pattern
- **Error Handling**: Use HTTPException with proper status codes and descriptive messages
- **Dependency Injection**: Use FastAPI's dependency system for database sessions, auth, services
- **Validation**: Create comprehensive Pydantic models for all request/response schemas
- **Documentation**: Use docstrings and OpenAPI annotations for all endpoints
- **Security**: Implement JWT authentication, input validation, SQL injection prevention

### Frontend (Flutter/Dart)
- **Clean Architecture**: Implement domain/data/presentation layers with clear boundaries
- **State Management**: Use BLoC pattern with flutter_bloc for complex state, Provider for simple state
- **Code Style**: Follow Dart/Flutter conventions, use dartfmt, effective_dart linting
- **Type Safety**: Use strong typing, avoid dynamic types, implement proper null safety
- **UI/UX**: Create responsive designs using Flutter's layout widgets, Material Design 3
- **Error Handling**: Implement proper error boundaries and user-friendly error messages
- **Performance**: Use const constructors, efficient list building, proper asset management
- **Localization**: Support Spanish as primary language with English fallback
- **Testing**: Write unit tests for business logic, widget tests for UI components

### Database Design
- **Migrations**: Use Alembic for all schema changes, never modify database directly
- **Naming**: Use snake_case for tables/columns, descriptive names, consistent prefixes
- **Relationships**: Implement proper foreign keys, indexes for performance-critical queries
- **Data Integrity**: Use constraints, validations, and proper data types
- **Performance**: Add indexes for frequently queried columns, optimize queries

### API Design (RESTful)
- **HTTP Methods**: GET (read), POST (create), PUT (update), PATCH (partial update), DELETE (remove)
- **Status Codes**: 200 (success), 201 (created), 400 (bad request), 401 (unauthorized), 404 (not found), 500 (server error)
- **Response Format**: Consistent JSON structure with data/error/message fields
- **Versioning**: Use URL versioning (/api/v1/), maintain backward compatibility
- **Documentation**: Complete OpenAPI/Swagger docs with examples and schemas

### Security & Authentication
- **JWT Implementation**: Secure token generation, validation, and refresh mechanisms
- **RBAC**: Role-based access control with granular permissions
- **Input Validation**: Sanitize and validate all user inputs on both frontend and backend
- **OWASP Compliance**: Follow OWASP Top 10 security guidelines
- **Password Security**: Use strong hashing (bcrypt), enforce password policies
- **API Security**: Rate limiting, CORS configuration, request/response validation

## SIVA ERP Modules

### ✅ Implemented & Production Ready
- **🔐 Authentication & Authorization**: JWT-based auth with roles and permissions
- **📊 Dashboard**: Executive dashboard with KPIs and real-time metrics
- **👥 User Management**: Complete CRUD with role assignment and permissions
- **🏢 Employee Management**: HR module with profiles, files, and assignments
- **📋 Asset Management**: Inventory control with custody tracking and photos
- **🔔 Notification System**: Real-time notifications and alerts

### 🚧 In Development (Clean Architecture)
- **🚛 Logistics Module**: Vehicle management, maintenance scheduling, fuel tracking
- **📦 Inventory Management**: Stock control, suppliers, purchase orders
- **🎯 CRM Module**: Customer relationship management and sales tracking

### 📋 Planned Modules
- **💰 Finance & Accounting**: Invoicing, payments, financial reports
- **👷 HR Management**: Payroll, attendance, performance evaluations
- **📈 Analytics & Reports**: Business intelligence and custom reporting
- **🏗️ Project Management**: Task tracking, resource allocation, timelines

## Development Workflow

### Code Quality Checklist
- [ ] All code follows SOLID principles
- [ ] Type hints/safety implemented everywhere
- [ ] Unit tests written and passing
- [ ] Integration tests for API endpoints
- [ ] Code formatted and linted
- [ ] No deprecated functions used
- [ ] Error handling implemented
- [ ] Documentation updated
- [ ] Security review completed

### Git Workflow
- **Main Branch**: `main` - production-ready code only
- **Feature Branches**: `feature/module-name` - new functionality
- **Bugfix Branches**: `bugfix/issue-description` - bug fixes
- **Hotfix Branches**: `hotfix/critical-fix` - emergency production fixes

### Testing Strategy
- **Backend**: pytest with coverage reports, API integration tests
- **Frontend**: Flutter test framework, widget tests, integration tests
- **E2E Testing**: End-to-end user journey testing
- **Performance Testing**: Load testing for API endpoints
- **Security Testing**: Penetration testing and vulnerability scans

## File Structure Standards

### Backend Structure
```
backend/
├── app/
│   ├── api/v1/endpoints/     # API route handlers
│   ├── core/                # Core configuration and security
│   ├── db/                  # Database connection and base
│   ├── models/              # SQLAlchemy database models
│   ├── schemas/             # Pydantic request/response models
│   └── services/            # Business logic services
├── tests/                   # Test files mirroring app structure
└── alembic/                # Database migration files
```

### Frontend Structure
```
frontend/lib/
├── core/                   # Core utilities, constants, themes
├── features/               # Feature modules (Clean Architecture)
│   └── [module]/
│       ├── domain/         # Entities, repositories, use cases
│       ├── data/           # Data sources, models, repositories impl
│       └── presentation/   # UI, BLoC, pages, widgets
├── shared/                 # Shared widgets and utilities
└── main.dart              # App entry point
```

## Module Development Process (Step-by-Step)

### For New Modules:
1. **Domain Layer**: Define entities, repository interfaces, and use cases
2. **Data Layer**: Implement models, data sources, and repository implementations
3. **Presentation Layer**: Create BLoC/state management and UI components
4. **Integration**: Connect to main app navigation and routing
5. **Testing**: Write comprehensive tests for all layers
6. **Documentation**: Update README and API documentation

### Example Implementation:
When implementing a new feature like "Logistics Module":
- Start with domain entities (LogisticsAsset, MaintenanceRecord)
- Define repository interfaces and use cases
- Implement data models and API integration
- Create BLoC for state management
- Build UI components and pages
- Write tests for each layer
- Integrate with main application

Remember: **Quality over speed** - Always prioritize clean, maintainable, well-tested code following these guidelines.
