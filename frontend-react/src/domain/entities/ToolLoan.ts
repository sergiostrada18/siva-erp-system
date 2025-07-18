import { BaseEntity, LoanStatus } from '../../core/types';

export interface ToolLoan extends BaseEntity {
  toolName: string;
  employeeId: string;
  loanDate: Date;
  expectedReturnDate: Date;
  returnDate?: Date;
  status: LoanStatus;
  condition: string;
  purpose?: string;
}