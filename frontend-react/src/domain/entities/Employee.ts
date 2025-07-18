import { BaseEntity, EmployeeStatus } from '../../core/types';

export interface Employee extends BaseEntity {
  employeeId: string;
  fullName: string;
  email?: string;
  phone?: string;
  position: string;
  department: string;
  hireDate: Date;
  salary: number;
  paymentMethod: PaymentMethod;
  status: EmployeeStatus;
  documents: string[];
  assignedAssets: string[];
}

export enum PaymentMethod {
  BANK_TRANSFER = 'bank_transfer',
  CASH = 'cash',
  CHECK = 'check'
}