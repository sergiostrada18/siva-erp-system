// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - User Stats Card Widget

import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';

class UserStatsCard extends StatelessWidget {
  final List<UserEntity> users;

  const UserStatsCard({
    super.key,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    final stats = _calculateStats();

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[800]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas de Usuarios',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.people,
                    label: 'Total',
                    value: stats['total'].toString(),
                    color: Colors.white,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.check_circle,
                    label: 'Activos',
                    value: stats['active'].toString(),
                    color: Colors.green[300]!,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.admin_panel_settings,
                    label: 'Admins',
                    value: stats['admins'].toString(),
                    color: Colors.orange[300]!,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.pause_circle,
                    label: 'Inactivos',
                    value: stats['inactive'].toString(),
                    color: Colors.grey[300]!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateStats() {
    int total = users.length;
    int active = users.where((u) => u.status == UserStatus.active).length;
    int inactive = users.where((u) => u.status == UserStatus.inactive).length;
    int admins = users.where((u) => u.role == UserRole.admin).length;

    return {
      'total': total,
      'active': active,
      'inactive': inactive,
      'admins': admins,
    };
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
