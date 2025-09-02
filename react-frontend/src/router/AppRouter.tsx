// ============================================================================
// SIVA ERP - CONFIGURACIÓN DE RUTAS
// ============================================================================

import React from 'react';
import {
  createBrowserRouter,
  RouterProvider,
  Navigate,
  Outlet,
} from 'react-router-dom';
import { useAuth } from '../stores/authStore';
import MainLayout from '../components/Layout/MainLayout';
import LoginPage from '../pages/LoginPage';
import DashboardPage from '../pages/DashboardPage';

// ============================================================================
// COMPONENTE DE PROTECCIÓN DE RUTAS
// ============================================================================

const ProtectedRoute: React.FC = () => {
  const { isAuthenticated } = useAuth();
  
  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }
  
  return <Outlet />;
};

// ============================================================================
// PÁGINAS TEMPORALES
// ============================================================================

const ComingSoonPage: React.FC<{ title: string }> = ({ title }) => (
  <div style={{ 
    display: 'flex', 
    alignItems: 'center', 
    justifyContent: 'center', 
    height: '400px',
    flexDirection: 'column',
    gap: '16px'
  }}>
    <h2>{title}</h2>
    <p>Esta funcionalidad estará disponible próximamente</p>
  </div>
);

// ============================================================================
// CONFIGURACIÓN DE RUTAS
// ============================================================================

const router = createBrowserRouter([
  {
    path: '/login',
    element: <LoginPage />,
  },
  {
    path: '/',
    element: <ProtectedRoute />,
    children: [
      {
        path: '',
        element: <MainLayout />,
        children: [
          {
            index: true,
            element: <Navigate to="/dashboard" replace />,
          },
          {
            path: 'dashboard',
            element: <DashboardPage />,
          },
          {
            path: 'employees',
            element: <ComingSoonPage title="Gestión de Empleados" />,
          },
          {
            path: 'employees/new',
            element: <ComingSoonPage title="Nuevo Empleado" />,
          },
          {
            path: 'assets',
            element: <ComingSoonPage title="Gestión de Activos" />,
          },
          {
            path: 'custody',
            element: <ComingSoonPage title="Resguardos" />,
          },
          {
            path: 'suppliers',
            element: <ComingSoonPage title="Proveedores" />,
          },
          {
            path: 'requisitions',
            element: <ComingSoonPage title="Requisiciones" />,
          },
          {
            path: 'logistics/vehicles',
            element: <ComingSoonPage title="Vehículos" />,
          },
          {
            path: 'logistics/maintenance',
            element: <ComingSoonPage title="Mantenimiento" />,
          },
          {
            path: 'projects',
            element: <ComingSoonPage title="Proyectos" />,
          },
          {
            path: 'tasks/my',
            element: <ComingSoonPage title="Mis Tareas" />,
          },
          {
            path: 'tasks/all',
            element: <ComingSoonPage title="Todas las Tareas" />,
          },
          {
            path: 'hse/incidents',
            element: <ComingSoonPage title="Incidentes HSE" />,
          },
          {
            path: 'it/assets',
            element: <ComingSoonPage title="Activos IT" />,
          },
          {
            path: 'it/tickets',
            element: <ComingSoonPage title="Tickets IT" />,
          },
          {
            path: 'reports',
            element: <ComingSoonPage title="Reportes" />,
          },
          {
            path: 'admin/users',
            element: <ComingSoonPage title="Gestión de Usuarios" />,
          },
        ],
      },
    ],
  },
]);

// ============================================================================
// COMPONENTE PRINCIPAL DEL ROUTER
// ============================================================================

const AppRouter: React.FC = () => {
  return <RouterProvider router={router} />;
};

export default AppRouter;
