// 🎴 IT Management Module - IT Asset Card Widget
// Widget para mostrar información de un activo IT en formato de tarjeta

import 'package:flutter/material.dart';
import '../../domain/entities/it_asset.dart';

class ITAssetCard extends StatelessWidget {
  final ITAsset asset;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onAssign;
  final VoidCallback? onUnassign;
  final VoidCallback? onDelete;

  const ITAssetCard({
    Key? key,
    required this.asset,
    this.onTap,
    this.onEdit,
    this.onAssign,
    this.onUnassign,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con tipo y estado
              Row(
                children: [
                  _buildTypeIcon(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${asset.brand} ${asset.model}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(theme, colorScheme),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Información principal
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.tag,
                      'Serie',
                      asset.serialNumber,
                      theme,
                    ),
                  ),
                  if (asset.location != null)
                    Expanded(
                      child: _buildInfoItem(
                        Icons.location_on,
                        'Ubicación',
                        asset.location!,
                        theme,
                      ),
                    ),
                ],
              ),
              
              if (asset.assignedToEmployeeName != null) ...[
                const SizedBox(height: 8),
                _buildInfoItem(
                  Icons.person,
                  'Asignado a',
                  asset.assignedToEmployeeName!,
                  theme,
                ),
              ],
              
              // Información adicional
              if (asset.purchaseDate != null || asset.warrantyExpiration != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (asset.purchaseDate != null)
                      Expanded(
                        child: _buildInfoItem(
                          Icons.calendar_today,
                          'Compra',
                          _formatDate(asset.purchaseDate!),
                          theme,
                        ),
                      ),
                    if (asset.warrantyExpiration != null)
                      Expanded(
                        child: _buildInfoItem(
                          Icons.shield,
                          'Garantía',
                          _formatDate(asset.warrantyExpiration!),
                          theme,
                          warning: _isWarrantyExpiring(asset.warrantyExpiration!),
                        ),
                      ),
                  ],
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                      tooltip: 'Editar',
                      iconSize: 20,
                    ),
                  
                  if (asset.assignedToEmployeeId == null && onAssign != null)
                    IconButton(
                      icon: const Icon(Icons.person_add_outlined),
                      onPressed: onAssign,
                      tooltip: 'Asignar',
                      iconSize: 20,
                    ),
                  
                  if (asset.assignedToEmployeeId != null && onUnassign != null)
                    IconButton(
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: onUnassign,
                      tooltip: 'Desasignar',
                      iconSize: 20,
                    ),
                  
                  if (onDelete != null)
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: colorScheme.error,
                      ),
                      onPressed: onDelete,
                      tooltip: 'Eliminar',
                      iconSize: 20,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcon() {
    IconData iconData;
    Color color;
    
    switch (asset.type) {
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
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconData,
        color: color,
        size: 20,
      ),
    );
  }

  Widget _buildStatusChip(ThemeData theme, ColorScheme colorScheme) {
    Color backgroundColor;
    Color textColor;
    String label;
    
    switch (asset.status) {
      case AssetStatus.active:
        backgroundColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green;
        label = 'Activo';
        break;
      case AssetStatus.inactive:
        backgroundColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey;
        label = 'Inactivo';
        break;
      case AssetStatus.maintenance:
        backgroundColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange;
        label = 'Mantenimiento';
        break;
      case AssetStatus.damaged:
        backgroundColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red;
        label = 'Dañado';
        break;
      case AssetStatus.retired:
        backgroundColor = Colors.brown.withValues(alpha: 0.1);
        textColor = Colors.brown;
        label = 'Retirado';
        break;
      case AssetStatus.assigned:
        backgroundColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue;
        label = 'Asignado';
        break;
      case AssetStatus.available:
        backgroundColor = Colors.teal.withValues(alpha: 0.1);
        textColor = Colors.teal;
        label = 'Disponible';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    IconData icon,
    String label,
    String value,
    ThemeData theme, {
    bool warning = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: warning
              ? Colors.orange
              : theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: warning ? Colors.orange : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
           '${date.month.toString().padLeft(2, '0')}/'
           '${date.year}';
  }

  bool _isWarrantyExpiring(DateTime warrantyDate) {
    final now = DateTime.now();
    final daysUntilExpiry = warrantyDate.difference(now).inDays;
    return daysUntilExpiry <= 30 && daysUntilExpiry >= 0;
  }
}
