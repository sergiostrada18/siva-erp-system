import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/bloc/logistics_asset_bloc.dart';
import 'presentation/bloc/logistics_asset_state.dart';
import 'presentation/widgets/logistics_dashboard_card.dart';
import 'presentation/widgets/quick_actions_grid.dart';
import 'presentation/widgets/recent_assets_list.dart';
import 'presentation/widgets/logistics_stats_card.dart';

/// Módulo principal de Logística implementado con Clean Architecture
/// Sigue principios SOLID: Single Responsibility, Open/Closed, Dependency Inversion
class LogisticsModuleFunctional extends StatelessWidget {
  const LogisticsModuleFunctional({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logística y Mantenimiento'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: const _LogisticsBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateAssetDialog(context),
        backgroundColor: Colors.blue,
        tooltip: 'Agregar Activo',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showCreateAssetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Nuevo Activo'),
        content: const Text('Funcionalidad en desarrollo'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _LogisticsBody extends StatelessWidget {
  const _LogisticsBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LogisticsAssetBloc, LogisticsAssetState>(
      builder: (context, state) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Estadísticas principales
              LogisticsStatsCard(),
              SizedBox(height: 16),
              
              // Acciones rápidas
              QuickActionsGrid(),
              SizedBox(height: 16),
              
              // Lista de activos recientes
              RecentAssetsList(),
              SizedBox(height: 16),
              
              // Dashboard cards
              LogisticsDashboardCard(),
            ],
          ),
        );
      },
    );
  }
}
