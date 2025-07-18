import { AssetRepository } from '../repositories/AssetRepository';
import { Asset } from '../entities/Asset';
import { QueryFilters } from '../../core/types';

export class AssetUseCases {
  constructor(private assetRepository: AssetRepository) {}

  async getAllAssets(filters?: QueryFilters) {
    return await this.assetRepository.getAll(filters);
  }

  async getAssetById(id: string) {
    return await this.assetRepository.getById(id);
  }

  async createAsset(asset: Omit<Asset, 'id' | 'createdAt' | 'updatedAt'>) {
    // Business logic validation
    if (!asset.name || asset.name.trim().length < 2) {
      throw new Error('El nombre del activo debe tener al menos 2 caracteres');
    }

    if (!asset.assetCode || asset.assetCode.trim().length < 3) {
      throw new Error('El código del activo debe tener al menos 3 caracteres');
    }

    if (!asset.category || asset.category.trim().length < 2) {
      throw new Error('La categoría debe tener al menos 2 caracteres');
    }

    if (!asset.location || asset.location.trim().length < 2) {
      throw new Error('La ubicación debe tener al menos 2 caracteres');
    }

    return await this.assetRepository.create(asset);
  }

  async updateAsset(id: string, asset: Partial<Asset>) {
    return await this.assetRepository.update(id, asset);
  }

  async deleteAsset(id: string) {
    return await this.assetRepository.delete(id);
  }

  async searchAssets(query: string) {
    if (query.trim().length < 2) {
      throw new Error('La búsqueda debe tener al menos 2 caracteres');
    }
    return await this.assetRepository.search(query);
  }

  async getAssetsByCategory(category: string) {
    return await this.assetRepository.getByCategory(category);
  }

  async getAssetsByLocation(location: string) {
    return await this.assetRepository.getByLocation(location);
  }

  async assignAssetToEmployee(assetId: string, employeeId: string) {
    return await this.assetRepository.assignToEmployee(assetId, employeeId);
  }

  async unassignAssetFromEmployee(assetId: string) {
    return await this.assetRepository.unassignFromEmployee(assetId);
  }
}