import { BaseEntity, AssetStatus } from '../../core/types';

export interface Asset extends BaseEntity {
  assetCode: string;
  name: string;
  description?: string;
  category: string;
  location: string;
  status: AssetStatus;
  purchaseDate?: Date;
  value?: number;
  assignedTo?: string;
}