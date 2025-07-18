import { create } from 'zustand';
import { devtools } from 'zustand/middleware';
import { Employee } from '../../domain/entities/Employee';
import { PaginatedResponse, QueryFilters } from '../../core/types';
import { EmployeeUseCases } from '../../domain/usecases/EmployeeUseCases';
import { EmployeeRepositoryImpl } from '../../data/repositories/EmployeeRepositoryImpl';

interface EmployeeState {
  employees: Employee[];
  selectedEmployee: Employee | null;
  totalCount: number;
  currentPage: number;
  pageSize: number;
  totalPages: number;
  isLoading: boolean;
  error: string | null;
  filters: QueryFilters;
}

interface EmployeeActions {
  fetchEmployees: (filters?: QueryFilters) => Promise<void>;
  fetchEmployeeById: (id: string) => Promise<void>;
  createEmployee: (employee: Omit<Employee, 'id' | 'createdAt' | 'updatedAt'>) => Promise<void>;
  updateEmployee: (id: string, employee: Partial<Employee>) => Promise<void>;
  deleteEmployee: (id: string) => Promise<void>;
  searchEmployees: (query: string) => Promise<void>;
  setSelectedEmployee: (employee: Employee | null) => void;
  setFilters: (filters: QueryFilters) => void;
  clearError: () => void;
  setLoading: (loading: boolean) => void;
}

type EmployeeStore = EmployeeState & EmployeeActions;

// Initialize use cases
const employeeRepository = new EmployeeRepositoryImpl();
const employeeUseCases = new EmployeeUseCases(employeeRepository);

export const useEmployeeStore = create<EmployeeStore>()(
  devtools(
    (set, get) => ({
      // State
      employees: [],
      selectedEmployee: null,
      totalCount: 0,
      currentPage: 1,
      pageSize: 20,
      totalPages: 0,
      isLoading: false,
      error: null,
      filters: { page: 1, pageSize: 20 },

      // Actions
      fetchEmployees: async (filters?: QueryFilters) => {
        set({ isLoading: true, error: null });
        try {
          const currentFilters = filters || get().filters;
          const response: PaginatedResponse<Employee> = await employeeUseCases.getAllEmployees(currentFilters);
          
          set({
            employees: response.data,
            totalCount: response.total,
            currentPage: response.page,
            pageSize: response.pageSize,
            totalPages: response.totalPages,
            filters: currentFilters,
            isLoading: false,
          });
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error al cargar empleados',
          });
        }
      },

      fetchEmployeeById: async (id: string) => {
        set({ isLoading: true, error: null });
        try {
          const employee = await employeeUseCases.getEmployeeById(id);
          set({
            selectedEmployee: employee,
            isLoading: false,
          });
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error al cargar empleado',
          });
        }
      },

      createEmployee: async (employee: Omit<Employee, 'id' | 'createdAt' | 'updatedAt'>) => {
        set({ isLoading: true, error: null });
        try {
          await employeeUseCases.createEmployee(employee);
          // Refresh the list
          await get().fetchEmployees(get().filters);
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error al crear empleado',
          });
          throw error;
        }
      },

      updateEmployee: async (id: string, employee: Partial<Employee>) => {
        set({ isLoading: true, error: null });
        try {
          const updatedEmployee = await employeeUseCases.updateEmployee(id, employee);
          
          // Update in the list
          const employees = get().employees.map(emp => 
            emp.id === id ? updatedEmployee : emp
          );
          
          set({
            employees,
            selectedEmployee: updatedEmployee,
            isLoading: false,
          });
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error al actualizar empleado',
          });
          throw error;
        }
      },

      deleteEmployee: async (id: string) => {
        set({ isLoading: true, error: null });
        try {
          await employeeUseCases.deleteEmployee(id);
          
          // Remove from the list
          const employees = get().employees.filter(emp => emp.id !== id);
          
          set({
            employees,
            selectedEmployee: null,
            isLoading: false,
          });
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error al eliminar empleado',
          });
          throw error;
        }
      },

      searchEmployees: async (query: string) => {
        set({ isLoading: true, error: null });
        try {
          const employees = await employeeUseCases.searchEmployees(query);
          set({
            employees,
            isLoading: false,
          });
        } catch (error: any) {
          set({
            isLoading: false,
            error: error.message || 'Error en la búsqueda',
          });
        }
      },

      setSelectedEmployee: (employee: Employee | null) => {
        set({ selectedEmployee: employee });
      },

      setFilters: (filters: QueryFilters) => {
        set({ filters });
      },

      clearError: () => set({ error: null }),

      setLoading: (loading: boolean) => set({ isLoading: loading }),
    }),
    {
      name: 'employee-store',
    }
  )
);