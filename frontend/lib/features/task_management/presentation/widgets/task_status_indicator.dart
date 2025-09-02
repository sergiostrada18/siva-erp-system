/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📊 Widget TaskStatusIndicator
/// 
/// Muestra el estado de una tarea con colores e iconos distintivos.

import 'package:flutter/material.dart';

// Domain
import '../../domain/entities/task.dart';

/// Widget que muestra el estado de una tarea
class TaskStatusIndicator extends StatelessWidget {
  final TaskStatus status;
  final bool showLabel;
  final double size;

  const TaskStatusIndicator({
    super.key,
    required this.status,
    this.showLabel = true,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status, context);
    
    if (showLabel) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: config.backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              config.icon,
              size: 16,
              color: config.iconColor,
            ),
            const SizedBox(width: 6),
            Text(
              config.label,
              style: TextStyle(
                color: config.textColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Icon(
      config.icon,
      size: size,
      color: config.iconColor,
    );
  }

  /// Obtiene la configuración visual para el estado
  _StatusConfig _getStatusConfig(TaskStatus status, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    switch (status) {
      case TaskStatus.pending:
        return _StatusConfig(
          label: 'Pendiente',
          icon: Icons.hourglass_empty,
          backgroundColor: colorScheme.surfaceVariant,
          iconColor: colorScheme.onSurfaceVariant,
          textColor: colorScheme.onSurfaceVariant,
        );
      
      case TaskStatus.inProgress:
        return _StatusConfig(
          label: 'En Progreso',
          icon: Icons.play_circle_outline,
          backgroundColor: Colors.blue.withOpacity(0.1),
          iconColor: Colors.blue,
          textColor: Colors.blue.shade700,
        );
      
      case TaskStatus.completed:
        return _StatusConfig(
          label: 'Completada',
          icon: Icons.check_circle,
          backgroundColor: Colors.green.withOpacity(0.1),
          iconColor: Colors.green,
          textColor: Colors.green.shade700,
        );
      
      case TaskStatus.cancelled:
        return _StatusConfig(
          label: 'Cancelada',
          icon: Icons.cancel,
          backgroundColor: Colors.red.withOpacity(0.1),
          iconColor: Colors.red,
          textColor: Colors.red.shade700,
        );
      
      case TaskStatus.overdue:
        return _StatusConfig(
          label: 'Vencida',
          icon: Icons.warning,
          backgroundColor: Colors.orange.withOpacity(0.1),
          iconColor: Colors.orange,
          textColor: Colors.orange.shade700,
        );
    }
  }
}

/// Configuración visual para un estado
class _StatusConfig {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;

  const _StatusConfig({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
  });
}
