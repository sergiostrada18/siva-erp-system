import { Employee } from '../entities/Employee';
import { PaginatedResponse, QueryFilters } from '../../core/types';

export interface EmployeeRepository {
  getAll(filters?: QueryFilters): Promise<PaginatedResponse<Employee>>;
  getById(id: string): Promise<Employee>;
  create(employee: Omit<Employee, 'id' | 'createdAt' | 'updatedAt'>): Promise<Employee>;
  update(id: string, employee: Partial<Employee>): Promise<Employee>;
  delete(id: string): Promise<void>;
  search(query: string): Promise<Employee[]>;
  getByDepartment(department: string): Promise<Employee[]>;
}