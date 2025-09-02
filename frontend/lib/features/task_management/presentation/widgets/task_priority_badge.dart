/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 🏷️ Widget TaskPriorityBadge
/// 
/// Muestra la prioridad de una tarea con colores distintivos.

import 'package:flutter/material.dart';

// Domain
import '../../domain/entities/task.dart';

/// Widget que muestra la prioridad de una tarea
class TaskPriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final bool compact;

  const TaskPriorityBadge({
    super.key,
    required this.priority,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getPriorityConfig(priority);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        border: Border.all(color: config.borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: compact ? 12 : 16,
            color: config.iconColor,
          ),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(
              config.label,
              style: TextStyle(
                color: config.textColor,
                fontWeight: FontWeight.w600,
                fontSize: compact ? 10 : 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Obtiene la configuración visual para la prioridad
  _PriorityConfig _getPriorityConfig(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return _PriorityConfig(
          label: 'Baja',
          icon: Icons.keyboard_arrow_down,
          backgroundColor: Colors.green.withOpacity(0.1),
          borderColor: Colors.green.withOpacity(0.3),
          iconColor: Colors.green,
          textColor: Colors.green.shade700,
        );
      
      case TaskPriority.medium:
        return _PriorityConfig(
          label: 'Media',
          icon: Icons.remove,
          backgroundColor: Colors.yellow.withOpacity(0.1),
          borderColor: Colors.yellow.withOpacity(0.3),
          iconColor: Colors.yellow.shade700,
          textColor: Colors.yellow.shade800,
        );
      
      case TaskPriority.high:
        return _PriorityConfig(
          label: 'Alta',
          icon: Icons.keyboard_arrow_up,
          backgroundColor: Colors.orange.withOpacity(0.1),
          borderColor: Colors.orange.withOpacity(0.3),
          iconColor: Colors.orange,
          textColor: Colors.orange.shade700,
        );
      
      case TaskPriority.critical:
        return _PriorityConfig(
          label: 'Crítica',
          icon: Icons.priority_high,
          backgroundColor: Colors.red.withOpacity(0.1),
          borderColor: Colors.red.withOpacity(0.3),
          iconColor: Colors.red,
          textColor: Colors.red.shade700,
        );
    }
  }
}

/// Configuración visual para una prioridad
class _PriorityConfig {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final Color textColor;

  const _PriorityConfig({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.textColor,
  });
}
