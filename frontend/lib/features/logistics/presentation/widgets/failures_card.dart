// Failures Card Widget following Clean Architecture principles
// Single Responsibility: Display asset failures and incidents

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/logistics_asset.dart';

class FailuresCard extends StatelessWidget {
  final LogisticsAsset asset;

  const FailuresCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Estadísticas de Fallas
        _buildFailureStatsCard(),
        const SizedBox(height: 16),
        // Lista de Fallas
        _buildFailuresListCard(),
      ],
    );
  }

  Widget _buildFailureStatsCard() {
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
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning,
                  color: Colors.red,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Estadísticas de Fallas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Fallas este mes',
                  '2',
                  Colors.orange,
                  Icons.report_problem,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Fallas este año',
                  '8',
                  Colors.red,
                  Icons.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Tiempo promedio de reparación',
                  '3.5 días',
                  Colors.blue,
                  Icons.access_time,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Disponibilidad',
                  '92%',
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFailuresListCard() {
    final failures = [
      {
        'id': '001',
        'fecha': DateTime.now().subtract(const Duration(days: 5)),
        'titulo': 'Falla en sistema de frenos',
        'descripcion': 'El sistema de frenos presenta ruidos anormales y reducción en la eficiencia de frenado',
        'prioridad': 'Alta',
        'estado': 'En reparación',
        'reportadoPor': 'Mario López',
        'asignadoA': 'Carlos Mendoza',
        'tiempoEstimado': '2 días',
        'costoEstimado': 2500.00,
      },
      {
        'id': '002',
        'fecha': DateTime.now().subtract(const Duration(days: 20)),
        'titulo': 'Problema en aire acondicionado',
        'descripcion': 'El aire acondicionado no enfría correctamente',
        'prioridad': 'Media',
        'estado': 'Reparado',
        'reportadoPor': 'Ana García',
        'asignadoA': 'Pedro Ruiz',
        'tiempoEstimado': '1 día',
        'costoEstimado': 800.00,
      },
      {
        'id': '003',
        'fecha': DateTime.now().subtract(const Duration(days: 45)),
        'titulo': 'Fuga de aceite',
        'descripcion': 'Se detectó una fuga menor de aceite en el motor',
        'prioridad': 'Media',
        'estado': 'Reparado',
        'reportadoPor': 'Luis Herrera',
        'asignadoA': 'Juan Pérez',
        'tiempoEstimado': '3 días',
        'costoEstimado': 1200.00,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: Colors.orange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Historial de Fallas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Reportar nueva falla
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Reportar Falla'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...failures.map((failure) => _buildFailureItem(failure)).toList(),
        ],
      ),
    );
  }

  Widget _buildFailureItem(Map<String, dynamic> failure) {
    Color priorityColor = _getPriorityColor(failure['prioridad']);
    Color statusColor = _getStatusColor(failure['estado']);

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
              Expanded(
                child: Text(
                  failure['titulo'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      failure['prioridad'],
                      style: TextStyle(
                        color: priorityColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      failure['estado'],
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            failure['descripcion'],
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                DateFormat('dd/MM/yyyy').format(failure['fecha']),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.person, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                failure['reportadoPor'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.build, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                failure['asignadoA'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                failure['tiempoEstimado'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.attach_money, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                '\$${NumberFormat('#,##0.00').format(failure['costoEstimado'])}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Alta':
        return Colors.red;
      case 'Media':
        return Colors.orange;
      case 'Baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Reparado':
        return Colors.green;
      case 'En reparación':
        return Colors.orange;
      case 'Pendiente':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
