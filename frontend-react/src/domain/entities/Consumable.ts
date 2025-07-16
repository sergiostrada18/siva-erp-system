import { BaseEntity } from '../../core/types';

export interface Consumable extends BaseEntity {
  name: string;
  description?: string;
  category: string;
  unit: string;
  currentStock: number;
  minimumStock: number;
  location: string;
  lastUpdated: Date;
}