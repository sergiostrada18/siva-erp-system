# Módulo de Izaje de Cargas - ERP System

## Overview
Este módulo permite calcular y planificar maniobras de izaje de cargas, incluyendo:
- Cálculo de tensiones y factores de seguridad
- Selección automática de grúas disponibles
- Simulación visual de la maniobra
- Generación de planes de izaje

## Características Principales

### 1. Calculadora de Izaje
- **Input de datos**: Peso, dimensiones, centro de gravedad
- **Cálculo automático**: Tensiones, factores de seguridad
- **Validación**: Capacidades vs. requerimientos

### 2. Gestión de Grúas
- **Base de datos**: Capacidades por radio de trabajo
- **Disponibilidad**: Estado en tiempo real
- **Mantenimiento**: Certificaciones y vencimientos

### 3. Simulación Visual
- **Diagrama 2D**: Representación gráfica de la maniobra
- **Ángulos y tensiones**: Visualización de fuerzas
- **Validación**: Indicadores de seguridad

### 4. Documentación
- **Plan de izaje**: Generado automáticamente
- **Checklist**: Puntos de verificación
- **Reportes**: Historial de maniobras

## Implementación Técnica

### Backend (FastAPI)
```
backend/app/
├── models/
│   ├── lifting_equipment.py    # Modelos de grúas y equipos
│   ├── lifting_calculation.py  # Cálculos de izaje
│   └── lifting_plan.py         # Planes de izaje
├── api/v1/endpoints/
│   └── lifting.py              # Endpoints del módulo
├── services/
│   ├── lifting_service.py      # Lógica de negocio
│   └── crane_service.py        # Gestión de grúas
└── schemas/
    └── lifting.py              # Esquemas de validación
```

### Frontend (Flutter)
```
frontend/lib/
├── models/
│   ├── lifting_equipment.dart  # Modelos de equipos
│   ├── lifting_calculation.dart # Cálculos
│   └── crane.dart              # Grúas
├── screens/
│   ├── lifting_calculator_screen.dart  # Calculadora principal
│   ├── crane_selection_screen.dart     # Selección de grúas
│   └── lifting_simulation_screen.dart  # Simulación visual
├── widgets/
│   ├── lifting_input_form.dart         # Formulario de entrada
│   ├── crane_capacity_chart.dart       # Gráfico de capacidades
│   └── lifting_diagram.dart            # Diagrama de simulación
└── services/
    └── lifting_service.dart            # Servicio de API
```

## Fases de Desarrollo

### Fase 1: Modelos y Backend
- [ ] Crear modelos de datos
- [ ] Implementar cálculos de izaje
- [ ] Desarrollar API endpoints

### Fase 2: Frontend Base
- [ ] Pantalla calculadora
- [ ] Formularios de entrada
- [ ] Integración con API

### Fase 3: Simulación Visual
- [ ] Diagrama 2D de la maniobra
- [ ] Visualización de tensiones
- [ ] Validación visual

### Fase 4: Funcionalidades Avanzadas
- [ ] Selección automática de grúas
- [ ] Generación de planes de izaje
- [ ] Reportes y documentación

¿Comenzamos con la Fase 1?
