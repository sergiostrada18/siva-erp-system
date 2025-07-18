import { ToolLoan } from '../entities/ToolLoan';
import { PaginatedResponse, QueryFilters } from '../../core/types';

export interface ToolLoanRepository {
  getAll(filters?: QueryFilters): Promise<PaginatedResponse<ToolLoan>>;
  getById(id: string): Promise<ToolLoan>;
  create(loan: Omit<ToolLoan, 'id' | 'createdAt' | 'updatedAt'>): Promise<ToolLoan>;
  update(id: string, loan: Partial<ToolLoan>): Promise<ToolLoan>;
  delete(id: string): Promise<void>;
  returnTool(id: string, condition: string): Promise<ToolLoan>;
  getByEmployee(employeeId: string): Promise<ToolLoan[]>;
  getActiveLoans(): Promise<ToolLoan[]>;
  getOverdueLoans(): Promise<ToolLoan[]>;
}