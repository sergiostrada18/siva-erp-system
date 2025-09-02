import 'package:flutter/material.dart';

/// Widget que muestra estadísticas principales de logística
/// Principio de Single Responsibility: Solo muestra estadísticas
class LogisticsStatsCard extends StatelessWidget {
  const LogisticsStatsCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas de Logística',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    title: 'Activos Totales',
                    value: '0',
                    icon: Icons.inventory,
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    title: 'En Mantenimiento',
                    value: '0',
                    icon: Icons.build,
                    color: Colors.orange,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    title: 'Disponibles',
                    value: '0',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}