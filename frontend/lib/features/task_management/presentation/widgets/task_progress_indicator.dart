/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📊 Widget TaskProgressIndicator
/// 
/// Muestra el progreso de una tarea con una barra visual.

import 'package:flutter/material.dart';

/// Widget que muestra el progreso de una tarea
class TaskProgressIndicator extends StatelessWidget {
  final double progress; // 0.0 a 1.0
  final bool showPercentage;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  const TaskProgressIndicator({
    super.key,
    required this.progress,
    this.showPercentage = false,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveProgress = progress.clamp(0.0, 1.0);
    final percentage = (effectiveProgress * 100).round();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPercentage) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$percentage%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _getProgressColor(effectiveProgress, context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        
        Container(
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor ?? 
                   Theme.of(context).colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: effectiveProgress,
            child: Container(
              decoration: BoxDecoration(
                color: color ?? _getProgressColor(effectiveProgress, context),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Obtiene el color del progreso basado en el porcentaje
  Color _getProgressColor(double progress, BuildContext context) {
    if (progress >= 1.0) {
      return Colors.green;
    } else if (progress >= 0.75) {
      return Colors.blue;
    } else if (progress >= 0.5) {
      return Colors.orange;
    } else if (progress > 0) {
      return Colors.red.shade300;
    } else {
      return Theme.of(context).colorScheme.surfaceVariant;
    }
  }
}

/// Widget animado de progreso
class AnimatedTaskProgressIndicator extends StatefulWidget {
  final double progress;
  final bool showPercentage;
  final double height;
  final Color? color;
  final Duration duration;

  const AnimatedTaskProgressIndicator({
    super.key,
    required this.progress,
    this.showPercentage = false,
    this.height = 8,
    this.color,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  State<AnimatedTaskProgressIndicator> createState() => 
      _AnimatedTaskProgressIndicatorState();
}

class _AnimatedTaskProgressIndicatorState 
    extends State<AnimatedTaskProgressIndicator>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedTaskProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.progress != widget.progress) {
      _previousProgress = _animation.value;
      _animation = Tween<double>(
        begin: _previousProgress,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return TaskProgressIndicator(
          progress: _animation.value,
          showPercentage: widget.showPercentage,
          height: widget.height,
          color: widget.color,
        );
      },
    );
  }
}
