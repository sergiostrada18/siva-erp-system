import 'package:flutter/material.dart';

/// Widget que muestra acciones rápidas para el módulo de logística
/// Principio de Single Responsibility: Solo maneja acciones rápidas
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({Key? key}) : super(key: key);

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
              'Acciones Rápidas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.5,
              children: [
                _QuickActionButton(
                  title: 'Nuevo Activo',
                  icon: Icons.add_circle,
                  color: Colors.blue,
                  onTap: () => _showComingSoon(context, 'Crear Nuevo Activo'),
                ),
                _QuickActionButton(
                  title: 'Solicitud Combustible',
                  icon: Icons.local_gas_station,
                  color: Colors.green,
                  onTap: () => _showComingSoon(context, 'Solicitud de Combustible'),
                ),
                _QuickActionButton(
                  title: 'Programar Mantenimiento',
                  icon: Icons.schedule,
                  color: Colors.orange,
                  onTap: () => _showComingSoon(context, 'Programar Mantenimiento'),
                ),
                _QuickActionButton(
                  title: 'Reportar Problema',
                  icon: Icons.report_problem,
                  color: Colors.red,
                  onTap: () => _showComingSoon(context, 'Reportar Problema'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Funcionalidad en desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          color: color.withValues(alpha: 0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}