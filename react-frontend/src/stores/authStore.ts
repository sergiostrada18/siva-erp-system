// ============================================================================
// SIVA ERP - STORE DE AUTENTICACIÓN SIMPLE SIN PERSIST
// ============================================================================

import { create } from 'zustand';
import { User } from '../types';

interface AuthState {
  // Estado
  user: User | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  error: string | null;

  // Acciones
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  setUser: (user: User) => void;
  clearError: () => void;
}

// Mock user para pruebas
const mockUser: User = {
  id: '1',
  email: 'admin@erp.com',
  name: 'Administrador',
  role: {
    id: '1',
    name: 'admin',
    description: 'Administrador del sistema',
    permissions: []
  },
  permissions: [
    { id: '1', name: 'Leer Empleados', resource: 'employees', action: 'read' },
    { id: '2', name: 'Crear Empleados', resource: 'employees', action: 'create' },
    { id: '3', name: 'Actualizar Empleados', resource: 'employees', action: 'update' },
    { id: '4', name: 'Eliminar Empleados', resource: 'employees', action: 'delete' },
    { id: '5', name: 'Leer Activos', resource: 'assets', action: 'read' },
    { id: '6', name: 'Crear Activos', resource: 'assets', action: 'create' },
    { id: '7', name: 'Actualizar Activos', resource: 'assets', action: 'update' },
    { id: '8', name: 'Eliminar Activos', resource: 'assets', action: 'delete' },
  ],
  isActive: true,
  createdAt: '2024-01-01'
};

export const useAuthStore = create<AuthState>((set) => ({
  // Estado inicial
  user: null,
  isAuthenticated: false,
  isLoading: false,
  error: null,

  // Acción de login
  login: async (email: string, password: string) => {
    set({ isLoading: true, error: null });

    try {
      // Simulación de API call - reemplazar con API real
      await new Promise(resolve => setTimeout(resolve, 1000));

      if (email === 'admin@erp.com' && password === 'admin123') {
        const token = 'mock-jwt-token-' + Date.now();
        
        set({
          user: mockUser,
          isAuthenticated: true,
          isLoading: false,
          error: null,
        });

        // Guardar en localStorage
        localStorage.setItem('auth_token', token);
        localStorage.setItem('user_data', JSON.stringify(mockUser));
      } else {
        throw new Error('Credenciales inválidas');
      }
    } catch (error: any) {
      set({
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: error.message || 'Error de autenticación',
      });
      
      localStorage.removeItem('auth_token');
      localStorage.removeItem('user_data');
    }
  },

  // Acción de logout
  logout: () => {
    set({
      user: null,
      isAuthenticated: false,
      isLoading: false,
      error: null,
    });

    localStorage.removeItem('auth_token');
    localStorage.removeItem('user_data');
  },

  // Establecer usuario
  setUser: (user: User) => {
    set({ 
      user, 
      isAuthenticated: true,
      error: null 
    });
  },

  // Limpiar error
  clearError: () => {
    set({ error: null });
  },
}));

// ============================================================================
// HOOK PARA VERIFICAR PERMISOS
// ============================================================================

export const usePermissions = () => {
  const user = useAuthStore((state) => state.user);

  const hasPermission = (resource: string, action: string): boolean => {
    if (!user || !user.permissions) return false;

    return user.permissions.some(
      (permission) =>
        permission.resource === resource && permission.action === action
    );
  };

  const hasRole = (roleName: string): boolean => {
    if (!user || !user.role) return false;
    return user.role.name === roleName;
  };

  const isAdmin = (): boolean => {
    return hasRole('admin') || hasRole('Admin');
  };

  const canCreate = (resource: string): boolean => {
    return hasPermission(resource, 'create') || isAdmin();
  };

  const canRead = (resource: string): boolean => {
    return hasPermission(resource, 'read') || isAdmin();
  };

  const canUpdate = (resource: string): boolean => {
    return hasPermission(resource, 'update') || isAdmin();
  };

  const canDelete = (resource: string): boolean => {
    return hasPermission(resource, 'delete') || isAdmin();
  };

  return {
    user,
    hasPermission,
    hasRole,
    isAdmin,
    canCreate,
    canRead,
    canUpdate,
    canDelete,
  };
};

// ============================================================================
// SELECTOR HOOKS ESPECÍFICOS
// ============================================================================

export const useAuth = () => {
  return useAuthStore((state) => ({
    user: state.user,
    isAuthenticated: state.isAuthenticated,
    isLoading: state.isLoading,
    error: state.error,
    login: state.login,
    logout: state.logout,
    clearError: state.clearError,
  }));
};

export const useUser = () => {
  return useAuthStore((state) => state.user);
};

export const useIsAuthenticated = () => {
  return useAuthStore((state) => state.isAuthenticated);
};