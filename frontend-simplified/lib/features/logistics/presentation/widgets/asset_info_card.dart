// Asset Info Card Widget following Clean Architecture principles
// Single Responsibility: Display general asset information

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/logistics_asset.dart';
import '../../domain/entities/logistics_enums.dart';

class AssetInfoCard extends StatelessWidget {
  final LogisticsAsset asset;

  const AssetInfoCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _getStatusColor(asset.status),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Icon(
                  _getAssetIcon(asset.type),
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      asset.assetCode,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(asset.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        asset.status.displayName,
                        style: TextStyle(
                          color: _getStatusColor(asset.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          _buildInfoRow('Tipo', asset.type.displayName),
          if (asset.brand != null) _buildInfoRow('Marca', asset.brand!),
          if (asset.model != null) _buildInfoRow('Modelo', asset.model!),
          if (asset.year != null) _buildInfoRow('Año', asset.year.toString()),
          if (asset.serialNumber != null) _buildInfoRow('Serie', asset.serialNumber!),
          _buildInfoRow('Fecha de Compra', DateFormat('dd/MM/yyyy').format(asset.purchaseDate)),
          _buildInfoRow('Valor de Compra', '\$${NumberFormat('#,##0.00').format(asset.purchasePrice)}'),
          if (asset.supplier != null) _buildInfoRow('Proveedor', asset.supplier!),
          if (asset.location != null) _buildInfoRow('Ubicación', asset.location!),
          if (asset.assignedTo != null) _buildInfoRow('Asignado a', asset.assignedTo!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(LogisticsAssetStatus status) {
    switch (status) {
      case LogisticsAssetStatus.active:
      case LogisticsAssetStatus.available:
      case LogisticsAssetStatus.inUse:
        return Colors.green;
      case LogisticsAssetStatus.maintenance:
      case LogisticsAssetStatus.repair:
        return Colors.orange;
      case LogisticsAssetStatus.outOfService:
        return Colors.red;
    }
  }

  IconData _getAssetIcon(LogisticsAssetType type) {
    switch (type) {
      case LogisticsAssetType.vehicle:
        return Icons.directions_car;
      case LogisticsAssetType.boat:
        return Icons.directions_boat;
      case LogisticsAssetType.airConditioning:
        return Icons.ac_unit;
      case LogisticsAssetType.weldingMachine:
        return Icons.build;
      case LogisticsAssetType.specializedEquipment:
        return Icons.precision_manufacturing;
    }
  }
}
