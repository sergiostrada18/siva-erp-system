import { EmployeeRepository } from '../repositories/EmployeeRepository';
import { Employee } from '../entities/Employee';
import { QueryFilters } from '../../core/types';

export class EmployeeUseCases {
  constructor(private employeeRepository: EmployeeRepository) {}

  async getAllEmployees(filters?: QueryFilters) {
    return await this.employeeRepository.getAll(filters);
  }

  async getEmployeeById(id: string) {
    return await this.employeeRepository.getById(id);
  }

  async createEmployee(employee: Omit<Employee, 'id' | 'createdAt' | 'updatedAt'>) {
    // Business logic validation
    if (!employee.fullName || employee.fullName.trim().length < 2) {
      throw new Error('El nombre completo debe tener al menos 2 caracteres');
    }

    if (!employee.position || employee.position.trim().length < 2) {
      throw new Error('El puesto debe tener al menos 2 caracteres');
    }

    if (!employee.department || employee.department.trim().length < 2) {
      throw new Error('El departamento debe tener al menos 2 caracteres');
    }

    if (employee.salary <= 0) {
      throw new Error('El salario debe ser mayor a 0');
    }

    return await this.employeeRepository.create(employee);
  }

  async updateEmployee(id: string, employee: Partial<Employee>) {
    return await this.employeeRepository.update(id, employee);
  }

  async deleteEmployee(id: string) {
    return await this.employeeRepository.delete(id);
  }

  async searchEmployees(query: string) {
    if (query.trim().length < 2) {
      throw new Error('La búsqueda debe tener al menos 2 caracteres');
    }
    return await this.employeeRepository.search(query);
  }

  async getEmployeesByDepartment(department: string) {
    return await this.employeeRepository.getByDepartment(department);
  }
}