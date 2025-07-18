// 📊 IT Management Module - IT Asset Statistics Card Widget
// Widget para mostrar estadísticas de activos IT

import 'package:flutter/material.dart';

class ITAssetStatisticsCard extends StatelessWidget {
  final Map<String, dynamic> statistics;

  const ITAssetStatisticsCard({
    Key? key,
    required this.statistics,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (statistics.isEmpty) return const SizedBox.shrink();
    
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 Resumen de Activos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              
              // Estadísticas principales
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Total',
                      statistics['total']?.toString() ?? '0',
                      Icons.computer,
                      colorScheme.primary,
                      theme,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Asignados',
                      statistics['assigned']?.toString() ?? '0',
                      Icons.person,
                      Colors.green,
                      theme,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Disponibles',
                      statistics['unassigned']?.toString() ?? '0',
                      Icons.check_circle,
                      Colors.blue,
                      theme,
                    ),
                  ),
                  if (statistics['expiredWarranty'] != null && statistics['expiredWarranty'] > 0)
                    Expanded(
                      child: _buildStatItem(
                        'Garantía vencida',
                        statistics['expiredWarranty']?.toString() ?? '0',
                        Icons.warning,
                        Colors.orange,
                        theme,
                      ),
                    ),
                ],
              ),
              
              // Porcentajes si están disponibles
              if (statistics['assignmentPercentage'] != null) ...[
                const SizedBox(height: 8),
                _buildProgressIndicator(
                  'Activos asignados',
                  statistics['assignmentPercentage'] / 100,
                  '${statistics['assignmentPercentage']}%',
                  Colors.green,
                  theme,
                ),
              ],
              
              if (statistics['warrantyExpiredPercentage'] != null && 
                  statistics['warrantyExpiredPercentage'] > 0) ...[
                const SizedBox(height: 4),
                _buildProgressIndicator(
                  'Garantía vencida',
                  statistics['warrantyExpiredPercentage'] / 100,
                  '${statistics['warrantyExpiredPercentage']}%',
                  Colors.orange,
                  theme,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Column(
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
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(
    String label,
    double progress,
    String percentage,
    Color color,
    ThemeData theme,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ),
        Expanded(
          flex: 3,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          percentage,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
