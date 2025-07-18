# Sistema ERP Integral - Frontend React

Frontend moderno para el Sistema ERP Integral desarrollado con React, TypeScript y Clean Architecture.

## ✅ Arquitectura Implementada

### 🏗️ Clean Architecture

El proyecto sigue estrictamente los principios de Clean Architecture con clara separación de responsabilidades:

```
src/
├── domain/                 # Capa de Dominio
│   ├── entities/          # Entidades de negocio
│   ├── repositories/      # Interfaces de repositorios
│   └── usecases/         # Casos de uso / Lógica de negocio
├── data/                  # Capa de Datos
│   ├── models/           # DTOs y modelos de datos
│   ├── services/         # Servicios API y mappers
│   └── repositories/     # Implementaciones de repositorios
├── presentation/          # Capa de Presentación
│   ├── components/       # Componentes UI y layout
│   ├── pages/           # Páginas principales
│   ├── store/           # Estado global (Zustand)
│   └── hooks/           # Hooks personalizados
├── shared/               # Componentes compartidos
│   ├── components/      # Componentes UI reutilizables
│   ├── hooks/          # Hooks compartidos
│   └── utils/          # Utilidades comunes
└── core/                # Configuración y tipos centrales
    ├── config/         # Configuración de la aplicación
    ├── types/          # Tipos TypeScript globales
    └── errors/         # Manejo centralizado de errores
```

### 🛠️ Stack Tecnológico

- **React 19.1** - Framework de UI
- **TypeScript** - Tipado estático
- **Vite** - Build tool y dev server
- **Tailwind CSS** - Framework de estilos utilitarios
- **Zustand** - Gestión de estado global
- **React Router v6** - Navegación y ruteo
- **React Hook Form** - Gestión de formularios
- **Axios** - Cliente HTTP
- **Zod** - Validación de esquemas

## 🚀 Características Implementadas

### ✅ Sistema de Autenticación
- Login con JWT
- Gestión de sesiones
- Rutas protegidas
- Logout automático

### ✅ Dashboard Principal
- Métricas resumidas del sistema
- Accesos rápidos a módulos
- Actividad reciente
- Diseño responsive

### ✅ Gestión de Empleados
- Lista paginada de empleados
- Búsqueda en tiempo real
- Filtros por departamento
- Integración completa con backend

### ✅ Componentes UI Reutilizables
- Button - Botón con variantes y estados
- Input - Campo de entrada con validación
- Card - Contenedor de contenido
- LoadingSpinner - Indicador de carga

### ✅ Layout y Navegación
- Sidebar responsive
- Header con información de usuario
- Navegación protegida
- Diseño mobile-first

## 📦 Instalación y Configuración

### Prerrequisitos
- Node.js 18+
- npm o yarn
- Backend ERP corriendo en puerto 8001

### Pasos de Instalación

1. **Instalar dependencias**
```bash
cd frontend-react
npm install
```

2. **Configurar variables de entorno**
```bash
# El archivo .env ya está configurado con:
VITE_API_BASE_URL=http://localhost:8001/api/v1
VITE_APP_NAME=Sistema ERP Integral
VITE_APP_VERSION=1.0.0
```

3. **Ejecutar en desarrollo**
```bash
npm run dev
```

4. **Compilar para producción**
```bash
npm run build
```

## 🔧 Scripts Disponibles

```bash
npm run dev          # Servidor de desarrollo
npm run build        # Compilar para producción
npm run preview      # Preview de la build
npm run lint         # Linter ESLint
```

## 🏛️ Principios de Clean Architecture

### 1. **Capa de Dominio**
- **Entidades**: Modelos de negocio puros sin dependencias externas
- **Repositorios**: Interfaces que definen contratos de datos
- **Casos de Uso**: Lógica de negocio encapsulada

### 2. **Capa de Datos**
- **DTOs**: Modelos de transferencia de datos del API
- **Servicios**: Cliente HTTP y mappers
- **Implementaciones**: Repositorios concretos

### 3. **Capa de Presentación**
- **Componentes**: UI y layout
- **Páginas**: Vistas principales
- **Estado**: Gestión global con Zustand

## 🎯 Funcionalidades Principales

### 🔐 Autenticación
- Formulario de login con validación
- Gestión de JWT tokens
- Rutas protegidas
- Manejo de sesiones

### 👥 Empleados
- Lista paginada
- Búsqueda en tiempo real
- Estados visuales
- Integración con backend

### 📊 Dashboard
- Métricas del sistema
- Accesos rápidos
- Actividad reciente
- Diseño responsive

---

**✅ Frontend React con Clean Architecture - Completamente Implementado**

*Sistema ERP Integral v1.0.0 - Desarrollado con React 19 + TypeScript + Clean Architecture*