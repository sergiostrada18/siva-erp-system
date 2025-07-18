// 🎫 IT Management Module - IT Ticket Card Widget
// Widget de tarjeta para mostrar información del ticket

import 'package:flutter/material.dart';
import '../../domain/entities/it_ticket.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';

class ITTicketCard extends StatelessWidget {
  final ITTicket ticket;
  final VoidCallback? onTap;
  final Function(TicketStatus)? onStatusChanged;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const ITTicketCard({
    super.key,
    required this.ticket,
    this.onTap,
    this.onStatusChanged,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getPriorityColor(ticket.priority).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildTitle(),
              const SizedBox(height: 8),
              _buildDescription(),
              const SizedBox(height: 12),
              _buildFooter(),
              if (onStatusChanged != null || onDelete != null || onEdit != null)
                _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Header con número de ticket, tipo y prioridad
  Widget _buildHeader() {
    return Row(
      children: [
        // Icono del tipo de ticket
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getTypeIcon(ticket.type),
            size: 20,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        
        // Número de ticket
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ticket.ticketNumber,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              Text(
                _getTypeText(ticket.type),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        
        // Badge de prioridad
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getPriorityColor(ticket.priority),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _getPriorityText(ticket.priority),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  /// Título del ticket
  Widget _buildTitle() {
    return Text(
      ticket.title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Descripción del ticket
  Widget _buildDescription() {
    if (ticket.description.isEmpty) return const SizedBox.shrink();
    
    return Text(
      ticket.description,
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 14,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Footer con estado, asignado y fecha
  Widget _buildFooter() {
    return Column(
      children: [
        // Primera fila: Estado y técnico asignado
        Row(
          children: [
            // Badge de estado
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(ticket.status),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getStatusText(ticket.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Spacer(),
            
            // Técnico asignado
            if (ticket.assignedToTechnicianName != null)
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    ticket.assignedToTechnicianName!,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        
        // Segunda fila: Reportado por y fecha
        Row(
          children: [
            // Reportado por
            Icon(
              Icons.report_outlined,
              size: 16,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              'Por: ${ticket.reportedByName}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const Spacer(),
            
            // Fecha de creación
            Icon(
              Icons.access_time,
              size: 16,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              DateFormatter.formatDate(ticket.createdAt),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        
        // Tercera fila: Activo relacionado (si existe)
        if (ticket.relatedAssetName != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.devices_outlined,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                'Activo: ${ticket.relatedAssetName}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Acciones del ticket
  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Cambiar estado
            if (onStatusChanged != null)
              PopupMenuButton<TicketStatus>(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_horiz, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Cambiar',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                onSelected: onStatusChanged,
                itemBuilder: (context) => TicketStatus.values
                    .where((status) => status != ticket.status)
                    .map((status) => PopupMenuItem(
                          value: status,
                          child: Text(_getStatusText(status)),
                        ))
                    .toList(),
              ),
            
            if (onEdit != null) ...[
              const SizedBox(width: 8),
              // Botón editar
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, size: 16, color: Colors.blue[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Editar',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            if (onDelete != null) ...[
              const SizedBox(width: 8),
              // Botón eliminar
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete, size: 16, color: Colors.red[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Eliminar',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Helpers para obtener colores e iconos

  IconData _getTypeIcon(TicketType type) {
    switch (type) {
      case TicketType.incident:
        return Icons.report_problem_outlined;
      case TicketType.request:
        return Icons.request_page_outlined;
      case TicketType.change:
        return Icons.change_circle_outlined;
      case TicketType.problem:
        return Icons.bug_report_outlined;
      case TicketType.maintenance:
        return Icons.build_outlined;
      case TicketType.consultation:
        return Icons.help_outline;
      case TicketType.installation:
        return Icons.install_desktop_outlined;
      case TicketType.configuration:
        return Icons.settings_outlined;
    }
  }

  String _getTypeText(TicketType type) {
    switch (type) {
      case TicketType.incident:
        return 'Incidente';
      case TicketType.request:
        return 'Solicitud';
      case TicketType.change:
        return 'Cambio';
      case TicketType.problem:
        return 'Problema';
      case TicketType.maintenance:
        return 'Mantenimiento';
      case TicketType.consultation:
        return 'Consulta';
      case TicketType.installation:
        return 'Instalación';
      case TicketType.configuration:
        return 'Configuración';
    }
  }

  Color _getPriorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return Colors.green;
      case TicketPriority.medium:
        return Colors.orange;
      case TicketPriority.high:
        return Colors.red;
      case TicketPriority.critical:
        return Colors.red[900]!;
      case TicketPriority.urgent:
        return Colors.purple;
    }
  }

  String _getPriorityText(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return 'Baja';
      case TicketPriority.medium:
        return 'Media';
      case TicketPriority.high:
        return 'Alta';
      case TicketPriority.critical:
        return 'Crítica';
      case TicketPriority.urgent:
        return 'Urgente';
    }
  }

  Color _getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return Colors.blue;
      case TicketStatus.assigned:
        return Colors.indigo;
      case TicketStatus.inProgress:
        return Colors.orange;
      case TicketStatus.pendingUser:
        return Colors.amber;
      case TicketStatus.pendingTechnician:
        return Colors.deepOrange;
      case TicketStatus.resolved:
        return Colors.green;
      case TicketStatus.closed:
        return Colors.grey;
      case TicketStatus.cancelled:
        return Colors.red;
      case TicketStatus.escalated:
        return Colors.purple;
    }
  }

  String _getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Abierto';
      case TicketStatus.assigned:
        return 'Asignado';
      case TicketStatus.inProgress:
        return 'En Progreso';
      case TicketStatus.pendingUser:
        return 'Pendiente Usuario';
      case TicketStatus.pendingTechnician:
        return 'Pendiente Técnico';
      case TicketStatus.resolved:
        return 'Resuelto';
      case TicketStatus.closed:
        return 'Cerrado';
      case TicketStatus.cancelled:
        return 'Cancelado';
      case TicketStatus.escalated:
        return 'Escalado';
    }
  }
}
