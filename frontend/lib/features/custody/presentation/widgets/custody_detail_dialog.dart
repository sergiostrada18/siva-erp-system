/// Diálogo para mostrar el detalle completo de un resguardo
/// Implementa vista detallada con información completa y Material Design 3
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/custody.dart';
import 'full_return_dialog.dart';
import 'partial_return_dialog.dart';

class CustodyDetailDialog extends StatelessWidget {
  final Custody custody;

  const CustodyDetailDialog({
    super.key,
    required this.custody,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 700, maxHeight: 600),
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainInfo(),
                    const SizedBox(height: 24),
                    _buildEmployeeInfo(),
                    const SizedBox(height: 24),
                    _buildAssetsSection(),
                    const SizedBox(height: 24),
                    _buildDatesSection(),
                    if (custody.assignmentNotes != null || custody.returnNotes != null) ...[
                      const SizedBox(height: 24),
                      _buildNotesSection(),
                    ],
                  ],
                ),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _getStatusColor(custody.status).withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getStatusColor(custody.status).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.assignment_ind,
              color: _getStatusColor(custody.status),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resguardo ${custody.custodyId}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(custody.status),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getStatusText(custody.status),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (custody.isOverdue) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'VENCIDO',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfo() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información General',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Tipo de Resguardo',
              _getCustodyTypeText(custody.custodyType),
              Icons.category,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Días en Resguardo',
              '${custody.currentDuration} días',
              Icons.schedule,
            ),
            if (custody.expectedReturnDate != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Días hasta Vencimiento',
                custody.isOverdue 
                    ? '${custody.daysUntilDue.abs()} días vencido'
                    : '${custody.daysUntilDue} días restantes',
                Icons.event,
                valueColor: custody.isOverdue ? Colors.red : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeInfo() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información del Empleado',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'ID Empleado',
              custody.employeeId,
              Icons.badge,
            ),
            if (custody.employeeName != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Nombre',
                custody.employeeName!,
                Icons.person,
              ),
            ],
            if (custody.employeeDepartment != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Departamento',
                custody.employeeDepartment!,
                Icons.business,
              ),
            ],
            if (custody.employeePosition != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Posición',
                custody.employeePosition!,
                Icons.work,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssetsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Activos del Resguardo',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                Text(
                  '${custody.assetsDetail.length} activos',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...custody.assetsDetail.map((asset) => _buildAssetItem(asset)),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetItem(CustodyAssetDetail asset) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getAssetStatusColor(asset.status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getAssetStatusColor(asset.status).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getAssetIcon(asset.assetType),
                size: 20,
                color: _getAssetStatusColor(asset.status),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  asset.assetName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getAssetStatusColor(asset.status),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getAssetStatusText(asset.status),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Código: ${asset.assetCode}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          if (asset.assetDescription != null) ...[
            const SizedBox(height: 4),
            Text(
              asset.assetDescription!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ],
          if (asset.returnedDate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Devuelto: ${DateFormat('dd/MM/yyyy HH:mm').format(asset.returnedDate!)}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF059669),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (asset.returnNotes != null) ...[
            const SizedBox(height: 4),
            Text(
              'Notas: ${asset.returnNotes!}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatesSection() {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fechas Importantes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Fecha de Asignación',
              dateFormat.format(custody.assignmentDate),
              Icons.assignment,
            ),
            if (custody.expectedReturnDate != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Fecha Esperada de Devolución',
                DateFormat('dd/MM/yyyy').format(custody.expectedReturnDate!),
                Icons.event,
                valueColor: custody.isOverdue ? Colors.red : null,
              ),
            ],
            if (custody.actualReturnDate != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Fecha Real de Devolución',
                dateFormat.format(custody.actualReturnDate!),
                Icons.assignment_returned,
                valueColor: const Color(0xFF059669),
              ),
            ],
            const SizedBox(height: 12),
            _buildInfoRow(
              'Creado',
              dateFormat.format(custody.createdAt),
              Icons.create,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Última Actualización',
              dateFormat.format(custody.updatedAt),
              Icons.update,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notas y Observaciones',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            if (custody.assignmentNotes != null) ...[
              _buildNoteItem(
                'Notas de Asignación',
                custody.assignmentNotes!,
                Icons.note_add,
                const Color(0xFF2563EB),
              ),
              if (custody.returnNotes != null) const SizedBox(height: 12),
            ],
            if (custody.returnNotes != null)
              _buildNoteItem(
                'Notas de Devolución',
                custody.returnNotes!,
                Icons.note,
                const Color(0xFF059669),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteItem(String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: valueColor ?? const Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Botones de acción para resguardos activos
          if (custody.status == CustodyStatus.active) ...[
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showPartialReturnDialog(context),
                  icon: const Icon(Icons.assignment_return),
                  label: const Text('Devolución Parcial'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orange[700],
                    side: BorderSide(color: Colors.orange[300]!),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showFullReturnDialog(context),
                  icon: const Icon(Icons.assignment_returned),
                  label: const Text('Devolver Todo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
          
          // Botón cerrar
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showPartialReturnDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => PartialReturnDialog(custody: custody),
    );
  }

  void _showFullReturnDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => FullReturnDialog(custody: custody),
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

  Color _getAssetStatusColor(AssetCustodyStatus status) {
    switch (status) {
      case AssetCustodyStatus.active:
        return const Color(0xFF059669);
      case AssetCustodyStatus.returned:
        return const Color(0xFF64748B);
      case AssetCustodyStatus.lost:
        return const Color(0xFFDC2626);
      case AssetCustodyStatus.damaged:
        return const Color(0xFFF59E0B);
    }
  }

  String _getAssetStatusText(AssetCustodyStatus status) {
    switch (status) {
      case AssetCustodyStatus.active:
        return 'ACTIVO';
      case AssetCustodyStatus.returned:
        return 'DEVUELTO';
      case AssetCustodyStatus.lost:
        return 'PERDIDO';
      case AssetCustodyStatus.damaged:
        return 'DAÑADO';
    }
  }

  String _getCustodyTypeText(CustodyType type) {
    switch (type) {
      case CustodyType.assignment:
        return 'Asignación';
      case CustodyType.temporaryLoan:
        return 'Préstamo Temporal';
      case CustodyType.permanentAssignment:
        return 'Asignación Permanente';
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
