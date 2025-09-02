// Maintenance Schedule Card Widget following Clean Architecture principles
// Single Responsibility: Display maintenance schedule and history

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/logistics_asset.dart';

class MaintenanceScheduleCard extends StatelessWidget {
  final LogisticsAsset asset;

  const MaintenanceScheduleCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Próximo Mantenimiento
        _buildUpcomingMaintenanceCard(),
        const SizedBox(height: 16),
        // Historial de Mantenimiento
        _buildMaintenanceHistoryCard(),
      ],
    );
  }

  Widget _buildUpcomingMaintenanceCard() {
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.schedule,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Próximo Mantenimiento',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      'Fecha programada: ${DateFormat('dd/MM/yyyy').format(DateTime.now().add(const Duration(days: 15)))}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.build, size: 16, color: Colors.amber),
                    const SizedBox(width: 8),
                    const Text(
                      'Tipo: Mantenimiento preventivo',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.amber),
                    const SizedBox(width: 8),
                    const Text(
                      'Faltan 15 días',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Navegar a programar mantenimiento
            },
            icon: const Icon(Icons.edit_calendar),
            label: const Text('Programar Mantenimiento'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceHistoryCard() {
    final historialMantenimiento = [
      {
        'fecha': DateTime.now().subtract(const Duration(days: 30)),
        'tipo': 'Mantenimiento Preventivo',
        'descripcion': 'Cambio de aceite y filtros',
        'tecnico': 'Juan Pérez',
        'costo': 1500.00,
        'estado': 'Completado',
      },
      {
        'fecha': DateTime.now().subtract(const Duration(days: 90)),
        'tipo': 'Reparación',
        'descripcion': 'Cambio de llantas delanteras',
        'tecnico': 'Carlos Mendoza',
        'costo': 3500.00,
        'estado': 'Completado',
      },
      {
        'fecha': DateTime.now().subtract(const Duration(days: 180)),
        'tipo': 'Mantenimiento Preventivo',
        'descripcion': 'Revisión general y afinación',
        'tecnico': 'María García',
        'costo': 2200.00,
        'estado': 'Completado',
      },
    ];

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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.history,
                  color: Colors.green,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Historial de Mantenimiento',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...historialMantenimiento.map((mantenimiento) => _buildMaintenanceItem(mantenimiento)).toList(),
        ],
      ),
    );
  }

  Widget _buildMaintenanceItem(Map<String, dynamic> mantenimiento) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                mantenimiento['tipo'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  mantenimiento['estado'],
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            mantenimiento['descripcion'],
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                DateFormat('dd/MM/yyyy').format(mantenimiento['fecha']),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.person, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                mantenimiento['tecnico'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.attach_money, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                '\$${NumberFormat('#,##0.00').format(mantenimiento['costo'])}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
