import { BaseEntity, UserRole } from '../../core/types';

export interface User extends BaseEntity {
  email: string;
  fullName: string;
  role: UserRole;
  isActive: boolean;
  isSuperuser: boolean;
  lastLogin?: Date;
}