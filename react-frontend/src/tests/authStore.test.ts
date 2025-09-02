// ============================================================================
// SIVA ERP - PRUEBAS UNITARIAS DEL AUTH STORE
// ============================================================================

import { renderHook, act } from '@testing-library/react';
import { useAuthStore, useAuth, usePermissions } from '../stores/authStore';

describe('AuthStore', () => {
  beforeEach(() => {
    // Limpiar el store antes de cada prueba
    useAuthStore.setState({
      user: null,
      isAuthenticated: false,
      isLoading: false,
      error: null,
    });
    localStorage.clear();
  });

  describe('Login', () => {
    test('debe hacer login exitosamente con credenciales válidas', async () => {
      const { result } = renderHook(() => useAuth());

      await act(async () => {
        await result.current.login('admin@erp.com', 'admin123');
      });

      expect(result.current.isAuthenticated).toBe(true);
      expect(result.current.user).toBeTruthy();
      expect(result.current.user?.email).toBe('admin@erp.com');
      expect(result.current.error).toBeNull();
      expect(localStorage.getItem('auth_token')).toBeTruthy();
    });

    test('debe fallar con credenciales inválidas', async () => {
      const { result } = renderHook(() => useAuth());

      await act(async () => {
        try {
          await result.current.login('invalid@email.com', 'wrongpassword');
        } catch (error) {
          // Expected error
        }
      });

      expect(result.current.isAuthenticated).toBe(false);
      expect(result.current.user).toBeNull();
      expect(result.current.error).toBeTruthy();
      expect(localStorage.getItem('auth_token')).toBeNull();
    });

    test('debe mostrar loading durante el login', async () => {
      const { result } = renderHook(() => useAuth());

      const loginPromise = act(async () => {
        await result.current.login('admin@erp.com', 'admin123');
      });

      // Durante el login, isLoading debe ser true
      expect(result.current.isLoading).toBe(true);

      await loginPromise;

      // Después del login, isLoading debe ser false
      expect(result.current.isLoading).toBe(false);
    });
  });

  describe('Logout', () => {
    test('debe hacer logout correctamente', async () => {
      const { result } = renderHook(() => useAuth());

      // Primero hacer login
      await act(async () => {
        await result.current.login('admin@erp.com', 'admin123');
      });

      expect(result.current.isAuthenticated).toBe(true);

      // Luego hacer logout
      act(() => {
        result.current.logout();
      });

      expect(result.current.isAuthenticated).toBe(false);
      expect(result.current.user).toBeNull();
      expect(localStorage.getItem('auth_token')).toBeNull();
    });
  });

  describe('Permisos', () => {
    test('debe verificar permisos correctamente para admin', async () => {
      const { result: authResult } = renderHook(() => useAuth());
      const { result: permissionsResult } = renderHook(() => usePermissions());

      // Login como admin
      await act(async () => {
        await authResult.current.login('admin@erp.com', 'admin123');
      });

      expect(permissionsResult.current.isAdmin()).toBe(true);
      expect(permissionsResult.current.canCreate('employees')).toBe(true);
      expect(permissionsResult.current.canRead('employees')).toBe(true);
      expect(permissionsResult.current.canUpdate('employees')).toBe(true);
      expect(permissionsResult.current.canDelete('employees')).toBe(true);
    });

    test('debe verificar permisos específicos', async () => {
      const { result: authResult } = renderHook(() => useAuth());
      const { result: permissionsResult } = renderHook(() => usePermissions());

      // Login como admin
      await act(async () => {
        await authResult.current.login('admin@erp.com', 'admin123');
      });

      expect(permissionsResult.current.hasPermission('employees', 'read')).toBe(true);
      expect(permissionsResult.current.hasPermission('assets', 'create')).toBe(true);
      expect(permissionsResult.current.hasRole('admin')).toBe(true);
    });
  });

  describe('Error Handling', () => {
    test('debe limpiar errores correctamente', async () => {
      const { result } = renderHook(() => useAuth());

      // Provocar un error con credenciales inválidas
      await act(async () => {
        try {
          await result.current.login('invalid@email.com', 'wrong');
        } catch (error) {
          // Expected error
        }
      });

      expect(result.current.error).toBeTruthy();

      // Limpiar el error
      act(() => {
        result.current.clearError();
      });

      expect(result.current.error).toBeNull();
    });
  });
});
