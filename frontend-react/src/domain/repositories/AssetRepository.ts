import { Asset } from '../entities/Asset';
import { PaginatedResponse, QueryFilters } from '../../core/types';

export interface AssetRepository {
  getAll(filters?: QueryFilters): Promise<PaginatedResponse<Asset>>;
  getById(id: string): Promise<Asset>;
  create(asset: Omit<Asset, 'id' | 'createdAt' | 'updatedAt'>): Promise<Asset>;
  update(id: string, asset: Partial<Asset>): Promise<Asset>;
  delete(id: string): Promise<void>;
  search(query: string): Promise<Asset[]>;
  getByCategory(category: string): Promise<Asset[]>;
  getByLocation(location: string): Promise<Asset[]>;
  assignToEmployee(assetId: string, employeeId: string): Promise<Asset>;
  unassignFromEmployee(assetId: string): Promise<Asset>;
}