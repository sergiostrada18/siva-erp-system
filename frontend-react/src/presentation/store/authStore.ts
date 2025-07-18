import { create } from 'zustand';
import { devtools, persist } from 'zustand/middleware';
import { User } from '../../domain/entities/User';
import { LoginRequest } from '../../domain/entities/Auth';
import { AuthUseCases } from '../../domain/usecases/AuthUseCases';
import { AuthRepositoryImpl } from '../../data/repositories/AuthRepositoryImpl';
import config from '../../core/config';

interface AuthState {
  user: User | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  error: string | null;
}

interface AuthActions {
  login: (credentials: LoginRequest) => Promise<void>;
  logout: () => Promise<void>;
  getCurrentUser: () => Promise<void>;
  clearError: () => void;
  setLoading: (loading: boolean) => void;
}

type AuthStore = AuthState & AuthActions;

// Initialize use cases
const authRepository = new AuthRepositoryImpl();
const authUseCases = new AuthUseCases(authRepository);

export const useAuthStore = create<AuthStore>()(
  devtools(
    persist(
      (set, get) => ({
        // State
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: null,

        // Actions
        login: async (credentials: LoginRequest) => {
          set({ isLoading: true, error: null });
          try {
            const response = await authUseCases.login(credentials);
            const user = await authUseCases.getCurrentUser();
            
            set({
              user,
              isAuthenticated: true,
              isLoading: false,
              error: null,
            });
          } catch (error: any) {
            set({
              isLoading: false,
              error: error.message || 'Error de autenticación',
            });
            throw error;
          }
        },

        logout: async () => {
          set({ isLoading: true });
          try {
            await authUseCases.logout();
            set({
              user: null,
              isAuthenticated: false,
              isLoading: false,
              error: null,
            });
          } catch (error: any) {
            // Continue with logout even if server request fails
            set({
              user: null,
              isAuthenticated: false,
              isLoading: false,
              error: null,
            });
          }
        },

        getCurrentUser: async () => {
          if (!authUseCases.isAuthenticated()) {
            set({ user: null, isAuthenticated: false });
            return;
          }

          set({ isLoading: true });
          try {
            const user = await authUseCases.getCurrentUser();
            set({
              user,
              isAuthenticated: !!user,
              isLoading: false,
            });
          } catch (error: any) {
            set({
              user: null,
              isAuthenticated: false,
              isLoading: false,
              error: error.message,
            });
          }
        },

        clearError: () => set({ error: null }),

        setLoading: (loading: boolean) => set({ isLoading: loading }),
      }),
      {
        name: 'auth-store',
        partialize: (state) => ({
          user: state.user,
          isAuthenticated: state.isAuthenticated,
        }),
      }
    ),
    {
      name: 'auth-store',
    }
  )
);

// Initialize auth state on app start
export const initializeAuth = async () => {
  const store = useAuthStore.getState();
  await store.getCurrentUser();
};