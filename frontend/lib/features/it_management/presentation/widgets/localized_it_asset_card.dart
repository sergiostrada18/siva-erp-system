import 'package:flutter/material.dart';
import '../../../../core/services/localization_service.dart';
import '../../domain/entities/it_asset.dart';

/// Localized version of ITAssetCard
class LocalizedITAssetCard extends StatelessWidget {
  final ITAsset asset;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAssign;
  final VoidCallback? onUnassign;

  const LocalizedITAssetCard({
    super.key,
    required this.asset,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onAssign,
    this.onUnassign,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              _buildAssetInfo(context),
              if (asset.purchaseDate != null || asset.warrantyExpiration != null) ...[
                const SizedBox(height: 8),
                _buildDates(context),
              ],
              if (asset.assignedToEmployeeName != null) ...[
                const SizedBox(height: 8),
                _buildAssigneeInfo(context),
              ],
              const SizedBox(height: 12),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _buildAssetIcon(context),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                asset.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (asset.model.isNotEmpty)
                Text(
                  '${asset.brand} ${asset.model}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
        ),
        _buildStatusChip(context),
      ],
    );
  }

  Widget _buildAssetIcon(BuildContext context) {
    IconData iconData;
    switch (asset.type) {
      case ITAssetType.computer:
        iconData = Icons.computer;
        break;
      case ITAssetType.laptop:
        iconData = Icons.laptop;
        break;
      case ITAssetType.server:
        iconData = Icons.dns;
        break;
      case ITAssetType.printer:
        iconData = Icons.print;
        break;
      case ITAssetType.camera:
        iconData = Icons.camera_alt;
        break;
      case ITAssetType.network:
        iconData = Icons.router;
        break;
      case ITAssetType.mobile:
        iconData = Icons.phone_android;
        break;
      case ITAssetType.tablet:
        iconData = Icons.tablet;
        break;
      case ITAssetType.monitor:
        iconData = Icons.monitor;
        break;
      case ITAssetType.ups:
        iconData = Icons.power;
        break;
      default:
        iconData = Icons.devices_other;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconData,
        color: Theme.of(context).primaryColor,
        size: 24,
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    final statusText = LocalizationUtils.getAssetStatusDisplayName(context, asset.status.name);
    final statusColor = asset.status.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAssetInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(
          context, 
          context.l10n.assetType, 
          LocalizationUtils.getAssetTypeDisplayName(context, asset.type.name)
        ),
        if (asset.serialNumber.isNotEmpty)
          _buildInfoRow(context, context.l10n.serialNumber, asset.serialNumber),
        if (asset.location?.isNotEmpty == true)
          _buildInfoRow(context, context.l10n.location, asset.location!),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDates(BuildContext context) {
    return Row(
      children: [
        if (asset.purchaseDate != null)
          Expanded(
            child: _buildDateInfo(
              context,
              context.l10n.purchaseDate,
              LocalizationUtils.formatDate(context, asset.purchaseDate!),
              Icons.shopping_cart,
            ),
          ),
        if (asset.purchaseDate != null && asset.warrantyExpiration != null)
          const SizedBox(width: 16),
        if (asset.warrantyExpiration != null)
          Expanded(
            child: _buildWarrantyInfo(context),
          ),
      ],
    );
  }

  Widget _buildDateInfo(BuildContext context, String label, String date, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
                Text(
                  date,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarrantyInfo(BuildContext context) {
    final warrantyStatus = LocalizationUtils.getWarrantyStatus(context, asset.warrantyExpiration);
    final isExpiringSoon = asset.warrantyExpiration != null && 
        asset.warrantyExpiration!.difference(DateTime.now()).inDays <= 30 &&
        asset.warrantyExpiration!.isAfter(DateTime.now());
    final isExpired = asset.warrantyExpiration != null && 
        asset.warrantyExpiration!.isBefore(DateTime.now());

    Color statusColor = Colors.green;
    IconData statusIcon = Icons.verified_user;

    if (isExpired) {
      statusColor = Colors.red;
      statusIcon = Icons.error;
    } else if (isExpiringSoon) {
      statusColor = Colors.orange;
      statusIcon = Icons.warning;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.warrantyExpiry,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontSize: 10,
                  ),
                ),
                Text(
                  warrantyStatus,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssigneeInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person,
            size: 16,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          Text(
            '${context.l10n.assignedTo}: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          Text(
            asset.assignedToEmployeeName!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        if (onEdit != null)
          _buildActionButton(
            context,
            context.l10n.edit,
            Icons.edit,
            onEdit!,
            Theme.of(context).primaryColor,
          ),
        if (onEdit != null) const SizedBox(width: 8),
        
        if (asset.status == AssetStatus.available && onAssign != null)
          _buildActionButton(
            context,
            context.l10n.assignAsset,
            Icons.person_add,
            onAssign!,
            Colors.green,
          ),
        
        if (asset.status == AssetStatus.assigned && onUnassign != null)
          _buildActionButton(
            context,
            context.l10n.unassignAsset,
            Icons.person_remove,
            onUnassign!,
            Colors.orange,
          ),
        
        const Spacer(),
        
        if (onDelete != null)
          _buildActionButton(
            context,
            context.l10n.delete,
            Icons.delete,
            onDelete!,
            Colors.red,
          ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String tooltip,
    IconData icon,
    VoidCallback onPressed,
    Color color,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            icon,
            size: 16,
            color: color,
          ),
        ),
      ),
    );
  }
}
