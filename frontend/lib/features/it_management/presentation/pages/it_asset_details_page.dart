// 📄 IT Management Module - IT Asset Details Page
// Página para mostrar detalles completos de un activo IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/it_asset_cubit.dart';
import '../bloc/it_asset_state.dart';
import '../../domain/entities/it_asset.dart';

class ITAssetDetailsPage extends StatelessWidget {
  final String assetId;

  const ITAssetDetailsPage({
    Key? key,
    required this.assetId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<ITAssetCubit>()..loadAssetDetails(assetId),
      child: ITAssetDetailsView(assetId: assetId),
    );
  }
}

class ITAssetDetailsView extends StatelessWidget {
  final String assetId;

  const ITAssetDetailsView({
    Key? key,
    required this.assetId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del Activo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Navegar a edición
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Edición en desarrollo...'),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ITAssetCubit, ITAssetState>(
        builder: (context, state) {
          if (state is ITAssetLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ITAssetError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar activo',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ITAssetCubit>().loadAssetDetails(assetId);
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (state is ITAssetDetailLoaded) {
            return _buildAssetDetails(context, state.asset);
          }

          return const Center(
            child: Text('Estado no reconocido'),
          );
        },
      ),
    );
  }

  Widget _buildAssetDetails(BuildContext context, ITAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con información básica
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildTypeIcon(asset.type),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              asset.name,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${asset.brand} ${asset.model}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      _buildStatusChip(context, asset.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Información básica
                  _buildInfoRow('Número de serie', asset.serialNumber),
                  if (asset.location != null)
                    _buildInfoRow('Ubicación', asset.location!),
                  if (asset.assignedToEmployeeName != null)
                    _buildInfoRow('Asignado a', asset.assignedToEmployeeName!),
                  if (asset.description != null)
                    _buildInfoRow('Descripción', asset.description!),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Información de compra y garantía
          if (asset.purchaseDate != null || asset.warrantyExpiration != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información de Compra',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    if (asset.purchaseDate != null)
                      _buildInfoRow('Fecha de compra', _formatDate(asset.purchaseDate!)),
                    if (asset.warrantyExpiration != null)
                      _buildInfoRow('Garantía hasta', _formatDate(asset.warrantyExpiration!)),
                    if (asset.purchasePrice != null)
                      _buildInfoRow('Precio', '\$${asset.purchasePrice!.toStringAsFixed(2)}'),
                    if (asset.supplier != null)
                      _buildInfoRow('Proveedor', asset.supplier!),
                    if (asset.invoiceNumber != null)
                      _buildInfoRow('Número de factura', asset.invoiceNumber!),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Especificaciones técnicas
          if (asset.specifications.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Especificaciones Técnicas',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    ...asset.specifications.entries.map((entry) =>
                      _buildInfoRow(entry.key, entry.value.toString())
                    ),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Información adicional
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información Adicional',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoRow('Protegido por UPS', asset.isProtectedByUPS ? 'Sí' : 'No'),
                  _buildInfoRow('Protegido por regulador', asset.isProtectedByRegulator ? 'Sí' : 'No'),
                  _buildInfoRow('Creado', _formatDate(asset.createdAt)),
                  _buildInfoRow('Actualizado', _formatDate(asset.updatedAt)),
                  _buildInfoRow('Creado por', asset.createdBy),
                  if (asset.lastModifiedBy != null)
                    _buildInfoRow('Modificado por', asset.lastModifiedBy!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeIcon(ITAssetType type) {
    IconData iconData;
    Color color;
    
    switch (type) {
      case ITAssetType.computer:
        iconData = Icons.desktop_windows;
        color = Colors.blue;
        break;
      case ITAssetType.laptop:
        iconData = Icons.laptop;
        color = Colors.green;
        break;
      case ITAssetType.server:
        iconData = Icons.dns;
        color = Colors.red;
        break;
      case ITAssetType.printer:
        iconData = Icons.print;
        color = Colors.purple;
        break;
      case ITAssetType.camera:
        iconData = Icons.camera_alt;
        color = Colors.orange;
        break;
      case ITAssetType.network:
        iconData = Icons.router;
        color = Colors.teal;
        break;
      case ITAssetType.mobile:
        iconData = Icons.smartphone;
        color = Colors.pink;
        break;
      case ITAssetType.tablet:
        iconData = Icons.tablet;
        color = Colors.indigo;
        break;
      case ITAssetType.monitor:
        iconData = Icons.monitor;
        color = Colors.cyan;
        break;
      case ITAssetType.ups:
        iconData = Icons.battery_charging_full;
        color = Colors.amber;
        break;
      default:
        iconData = Icons.computer;
        color = Colors.grey;
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        color: color,
        size: 32,
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, AssetStatus status) {
    Color backgroundColor;
    Color textColor;
    String label;
    
    switch (status) {
      case AssetStatus.active:
        backgroundColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        label = 'Activo';
        break;
      case AssetStatus.inactive:
        backgroundColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey;
        label = 'Inactivo';
        break;
      case AssetStatus.maintenance:
        backgroundColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        label = 'Mantenimiento';
        break;
      case AssetStatus.damaged:
        backgroundColor = Colors.red.withOpacity(0.1);
        textColor = Colors.red;
        label = 'Dañado';
        break;
      case AssetStatus.retired:
        backgroundColor = Colors.brown.withOpacity(0.1);
        textColor = Colors.brown;
        label = 'Retirado';
        break;
      case AssetStatus.assigned:
        backgroundColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue;
        label = 'Asignado';
        break;
      case AssetStatus.available:
        backgroundColor = Colors.teal.withOpacity(0.1);
        textColor = Colors.teal;
        label = 'Disponible';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
           '${date.month.toString().padLeft(2, '0')}/'
           '${date.year}';
  }
}
