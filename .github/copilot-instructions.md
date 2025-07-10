<!-- Use this file to provide workspace-specific custom instructions to Copilot. For more details, visit https://code.visualstudio.com/docs/copilot/copilot-customization#_use-a-githubcopilotinstructionsmd-file -->

# ERP System Development Guidelines

## Project Overview
This is a fullstack Enterprise Resource Planning (ERP) system with:
- **Backend**: FastAPI with PostgreSQL
- **Frontend**: React TypeScript with Vite
- **Architecture**: RESTful API with JWT authentication

## Code Standards

### Backend (Python/FastAPI)
- Use type hints for all function parameters and return values
- Follow PEP 8 style guidelines
- Use SQLAlchemy ORM for database operations
- Implement proper error handling with HTTPException
- Use dependency injection for database sessions and authentication
- Create Pydantic models for request/response validation

### Frontend (React/TypeScript)
- Use functional components with hooks
- Implement proper TypeScript types for all props and state
- Use React Query for API data fetching and caching
- Follow component composition patterns
- Use Tailwind CSS for styling
- Implement proper error boundaries

### Database
- Use Alembic for database migrations
- Follow proper naming conventions for tables and columns
- Implement proper foreign key relationships
- Add appropriate indexes for performance

### Security
- Implement JWT-based authentication
- Use role-based access control (RBAC)
- Validate all inputs on both frontend and backend
- Follow OWASP security guidelines

### API Design
- Follow RESTful conventions
- Use appropriate HTTP status codes
- Implement consistent error response format
- Add proper API documentation with OpenAPI/Swagger

## ERP Modules
When implementing ERP modules, consider:
- **Inventory**: Products, stock, warehouses, suppliers
- **CRM**: Customers, leads, opportunities, contacts
- **Finance**: Invoices, payments, accounting, budgets
- **HR**: Employees, payroll, attendance, performance
- **Reporting**: Dashboards, analytics, custom reports
