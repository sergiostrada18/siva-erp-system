import { Consumable } from '../entities/Consumable';
import { PaginatedResponse, QueryFilters } from '../../core/types';

export interface ConsumableRepository {
  getAll(filters?: QueryFilters): Promise<PaginatedResponse<Consumable>>;
  getById(id: string): Promise<Consumable>;
  create(consumable: Omit<Consumable, 'id' | 'createdAt' | 'updatedAt'>): Promise<Consumable>;
  update(id: string, consumable: Partial<Consumable>): Promise<Consumable>;
  delete(id: string): Promise<void>;
  updateStock(id: string, quantity: number): Promise<Consumable>;
  getLowStockItems(): Promise<Consumable[]>;
  getByCategory(category: string): Promise<Consumable[]>;
}