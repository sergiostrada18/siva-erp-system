/// Widget de tarjeta para mostrar información de un resguardo
/// Implementa Material Design 3 con información detallada del resguardo
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/custody.dart';

class CustodyCard extends StatelessWidget {
  final Custody custody;
  final VoidCallback? onTap;
  final VoidCallback? onReturn;
  final VoidCallback? onPartialReturn;

  const CustodyCard({
    super.key,
    required this.custody,
    this.onTap,
    this.onReturn,
    this.onPartialReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(custody.status).withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildContent(),
              const SizedBox(height: 12),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(custody.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _getStatusColor(custody.status).withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            _getStatusText(custody.status),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(custody.status),
            ),
          ),
        ),
        const Spacer(),
        if (custody.isOverdue)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'VENCIDO',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        const SizedBox(width: 8),
        Text(
          custody.custodyId,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(
          icon: Icons.person,
          label: 'Empleado',
          value: custody.employeeName ?? 'Sin asignar',
          color: const Color(0xFF2563EB),
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          icon: Icons.business,
          label: 'Departamento',
          value: custody.employeeDepartment ?? 'Sin departamento',
          color: const Color(0xFF059669),
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          icon: Icons.inventory,
          label: 'Activos',
          value: '${custody.assetsDetail.length} elementos',
          color: const Color(0xFF7C3AED),
        ),
        const SizedBox(height: 12),
        _buildAssetsSummary(),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssetsSummary() {
    final activeAssets = custody.activeAssets;
    final returnedAssets = custody.returnedAssets;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          if (activeAssets.isNotEmpty) ...[
            _buildAssetGroup(
              title: 'Activos Asignados (${activeAssets.length})',
              assets: activeAssets.take(3).toList(),
              remaining: activeAssets.length > 3 ? activeAssets.length - 3 : 0,
              color: const Color(0xFF059669),
            ),
          ],
          if (returnedAssets.isNotEmpty) ...[
            if (activeAssets.isNotEmpty) const SizedBox(height: 8),
            _buildAssetGroup(
              title: 'Activos Devueltos (${returnedAssets.length})',
              assets: returnedAssets.take(2).toList(),
              remaining: returnedAssets.length > 2 ? returnedAssets.length - 2 : 0,
              color: const Color(0xFF64748B),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAssetGroup({
    required String title,
    required List<CustodyAssetDetail> assets,
    required int remaining,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        ...assets.map((asset) => Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(
            children: [
              Icon(
                _getAssetIcon(asset.assetType),
                size: 12,
                color: color.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${asset.assetCode} - ${asset.assetName}',
                  style: TextStyle(
                    fontSize: 11,
                    color: color.withValues(alpha: 0.9),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        )),
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '... y $remaining más',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Expanded(
          child: _buildDateInfo(),
        ),
        if (custody.status == CustodyStatus.active) ...[
          const SizedBox(width: 12),
          _buildActionButtons(),
        ],
      ],
    );
  }

  Widget _buildDateInfo() {
    final dateFormat = DateFormat('dd/MM/yyyy');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asignado: ${dateFormat.format(custody.assignmentDate)}',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
        if (custody.expectedReturnDate != null)
          Text(
            'Vence: ${dateFormat.format(custody.expectedReturnDate!)}',
            style: TextStyle(
              fontSize: 12,
              color: custody.isOverdue ? Colors.red : const Color(0xFF64748B),
              fontWeight: custody.isOverdue ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        if (custody.actualReturnDate != null)
          Text(
            'Devuelto: ${dateFormat.format(custody.actualReturnDate!)}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF059669),
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (custody.activeAssets.length > 1)
          IconButton(
            onPressed: onPartialReturn,
            icon: const Icon(Icons.assignment_return),
            tooltip: 'Devolución Parcial',
            style: IconButton.styleFrom(
              backgroundColor: Colors.orange.withValues(alpha: 0.1),
              foregroundColor: Colors.orange,
            ),
          ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onReturn,
          icon: const Icon(Icons.assignment_returned),
          tooltip: 'Devolver Todo',
          style: IconButton.styleFrom(
            backgroundColor: Colors.green.withValues(alpha: 0.1),
            foregroundColor: Colors.green,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(CustodyStatus status) {
    switch (status) {
      case CustodyStatus.active:
        return const Color(0xFF059669);
      case CustodyStatus.returned:
        return const Color(0xFF64748B);
      case CustodyStatus.lost:
        return const Color(0xFFDC2626);
      case CustodyStatus.damaged:
        return const Color(0xFFF59E0B);
    }
  }

  String _getStatusText(CustodyStatus status) {
    switch (status) {
      case CustodyStatus.active:
        return 'ACTIVO';
      case CustodyStatus.returned:
        return 'DEVUELTO';
      case CustodyStatus.lost:
        return 'PERDIDO';
      case CustodyStatus.damaged:
        return 'DAÑADO';
    }
  }

  IconData _getAssetIcon(String assetType) {
    switch (assetType.toLowerCase()) {
      case 'laptop':
      case 'notebook':
      case 'computadora':
        return Icons.laptop;
      case 'monitor':
      case 'pantalla':
        return Icons.monitor;
      case 'mouse':
      case 'ratón':
        return Icons.mouse;
      case 'keyboard':
      case 'teclado':
        return Icons.keyboard;
      case 'phone':
      case 'teléfono':
      case 'celular':
        return Icons.phone_android;
      case 'tablet':
        return Icons.tablet;
      case 'printer':
      case 'impresora':
        return Icons.print;
      case 'headset':
      case 'audífonos':
        return Icons.headset;
      case 'cable':
        return Icons.cable;
      case 'charger':
      case 'cargador':
        return Icons.power;
      default:
        return Icons.devices_other;
    }
  }
}
