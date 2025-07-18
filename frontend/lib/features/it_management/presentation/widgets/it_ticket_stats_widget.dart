// 📊 IT Management Module - IT Ticket Stats Widget
// Widget para mostrar estadísticas de tickets IT

import 'package:flutter/material.dart';
import '../../domain/entities/it_ticket.dart';
import '../../../../core/theme/app_colors.dart';

class ITTicketStatsWidget extends StatelessWidget {
  final List<ITTicket> tickets;

  const ITTicketStatsWidget({
    super.key,
    required this.tickets,
  });

  @override
  Widget build(BuildContext context) {
    final stats = _calculateStats();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        children: [
          // Estadísticas principales
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard(
                'Total',
                stats['total'].toString(),
                Icons.assignment,
                Colors.blue,
                context,
              ),
              _buildStatCard(
                'Abiertos',
                stats['open'].toString(),
                Icons.new_releases,
                Colors.orange,
                context,
              ),
              _buildStatCard(
                'En Progreso',
                stats['inProgress'].toString(),
                Icons.work,
                Colors.indigo,
                context,
              ),
              _buildStatCard(
                'Resueltos',
                stats['resolved'].toString(),
                Icons.check_circle,
                Colors.green,
                context,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Gráfico de prioridades
          _buildPriorityChart(stats),
        ],
      ),
    );
  }

  /// Calcular estadísticas de los tickets
  Map<String, dynamic> _calculateStats() {
    final stats = <String, dynamic>{
      'total': tickets.length,
      'open': 0,
      'assigned': 0,
      'inProgress': 0,
      'resolved': 0,
      'closed': 0,
      'lowPriority': 0,
      'mediumPriority': 0,
      'highPriority': 0,
      'criticalPriority': 0,
    };

    for (final ticket in tickets) {
      // Contar por estado
      switch (ticket.status) {
        case TicketStatus.open:
          stats['open']++;
          break;
        case TicketStatus.assigned:
          stats['assigned']++;
          break;
        case TicketStatus.inProgress:
          stats['inProgress']++;
          break;
        case TicketStatus.pendingUser:
        case TicketStatus.pendingTechnician:
          stats['open']++; // Contar pendientes como abiertos
          break;
        case TicketStatus.resolved:
          stats['resolved']++;
          break;
        case TicketStatus.closed:
          stats['closed']++;
          break;
        case TicketStatus.cancelled:
        case TicketStatus.escalated:
          stats['closed']++; // Contar estos como cerrados
          break;
      }

      // Contar por prioridad
      switch (ticket.priority) {
        case TicketPriority.low:
          stats['lowPriority']++;
          break;
        case TicketPriority.medium:
          stats['mediumPriority']++;
          break;
        case TicketPriority.high:
          stats['highPriority']++;
          break;
        case TicketPriority.critical:
          stats['criticalPriority']++;
          break;
        case TicketPriority.urgent:
          stats['criticalPriority']++; // Contar urgente como crítico
          break;
      }
    }

    return stats;
  }

  /// Card de estadística individual
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    BuildContext context,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Gráfico de barras horizontal para prioridades
  Widget _buildPriorityChart(Map<String, dynamic> stats) {
    final total = stats['total'] as int;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.priority_high,
                size: 20,
                color: Colors.grey[700],
              ),
              const SizedBox(width: 8),
              Text(
                'Distribución por Prioridad',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Barras de prioridad
          _buildPriorityBar(
            'Crítica',
            stats['criticalPriority'],
            total,
            Colors.red[900]!,
          ),
          const SizedBox(height: 6),
          _buildPriorityBar(
            'Alta',
            stats['highPriority'],
            total,
            Colors.red,
          ),
          const SizedBox(height: 6),
          _buildPriorityBar(
            'Media',
            stats['mediumPriority'],
            total,
            Colors.orange,
          ),
          const SizedBox(height: 6),
          _buildPriorityBar(
            'Baja',
            stats['lowPriority'],
            total,
            Colors.green,
          ),
        ],
      ),
    );
  }

  /// Barra individual de prioridad
  Widget _buildPriorityBar(
    String label,
    int count,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (count / total) : 0.0;
    
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            count.toString(),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
