import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/maintenance_provider.dart';

/// Pantalla de gestión de mantenimiento
/// Implementa Clean Architecture y principios SOLID
class MaintenanceManagementScreen extends StatefulWidget {
  const MaintenanceManagementScreen({Key? key}) : super(key: key);

  @override
  State<MaintenanceManagementScreen> createState() => _MaintenanceManagementScreenState();
}

class _MaintenanceManagementScreenState extends State<MaintenanceManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MaintenanceProvider>(context, listen: false).fetchMaintenanceRecords();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Mantenimiento'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<MaintenanceProvider>(context, listen: false).fetchMaintenanceRecords();
            },
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _showCalendar(context),
            tooltip: 'Calendario de mantenimiento',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilters(context),
            tooltip: 'Filtros',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _scheduleNewMaintenance(context),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Programar mantenimiento',
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<MaintenanceProvider>(
      builder: (context, maintenanceProvider, child) {
        if (maintenanceProvider.isLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando registros de mantenimiento...'),
              ],
            ),
          );
        }

        if (maintenanceProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error al cargar datos',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(maintenanceProvider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    maintenanceProvider.clearError();
                    maintenanceProvider.fetchMaintenanceRecords();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Estadísticas rápidas
            _buildStatsSection(maintenanceProvider.maintenanceStats),
            // Lista de mantenimientos
            Expanded(
              child: _buildMaintenanceList(maintenanceProvider.maintenanceRecords),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsSection(Map<String, dynamic> stats) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'Programados',
              value: '${stats['scheduled'] ?? 0}',
              icon: Icons.schedule,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'En Progreso',
              value: '${stats['in_progress'] ?? 0}',
              icon: Icons.build,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Completados',
              value: '${stats['completed'] ?? 0}',
              icon: Icons.check_circle,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Vencidos',
              value: '${stats['overdue'] ?? 0}',
              icon: Icons.warning,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceList(List<Map<String, dynamic>> records) {
    if (records.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildEmptyState(),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.build, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Registros de Mantenimiento (${records.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return _MaintenanceRecordCard(record: record);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.build_outlined,
            size: 80,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No hay mantenimientos registrados',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Los mantenimientos aparecerán aquí una vez programados',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          Text(
            'Programa mantenimientos preventivos y correctivos',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showCalendar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Calendario de mantenimiento - En desarrollo'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showFilters(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filtros - En desarrollo'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _scheduleNewMaintenance(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Programar Mantenimiento'),
        content: const Text('Formulario de programación - En desarrollo'),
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

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceRecordCard extends StatelessWidget {
  final Map<String, dynamic> record;

  const _MaintenanceRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final assetCode = record['asset_code'] ?? 'N/A';
    final assetName = record['asset_name'] ?? 'Sin nombre';
    final maintenanceType = record['maintenance_type'] ?? 'N/A';
    final status = record['status'] ?? 'N/A';
    final description = record['description'] ?? 'Sin descripción';
    final technicianName = record['technician_name'] ?? 'No asignado';
    final estimatedCost = record['estimated_cost'] ?? 0.0;
    final actualCost = record['actual_cost'];
    final scheduledDateStr = record['scheduled_date'];
    final completedDateStr = record['completed_date'];

    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.schedule;
    
    switch (status) {
      case 'scheduled':
        statusColor = Colors.blue;
        statusIcon = Icons.schedule;
        break;
      case 'in_progress':
        statusColor = Colors.orange;
        statusIcon = Icons.build;
        break;
      case 'completed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
    }

    String formattedScheduledDate = 'No programada';
    if (scheduledDateStr != null) {
      try {
        final date = DateTime.parse(scheduledDateStr);
        formattedScheduledDate = '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        formattedScheduledDate = 'Fecha inválida';
      }
    }

    String formattedCompletedDate = 'Pendiente';
    if (completedDateStr != null) {
      try {
        final date = DateTime.parse(completedDateStr);
        formattedCompletedDate = '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        formattedCompletedDate = 'Fecha inválida';
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(statusIcon, color: statusColor, size: 24),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                '$assetCode - $assetName',
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getStatusLabel(status),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: _DetailRow(
                    icon: Icons.person,
                    label: 'Técnico',
                    value: technicianName,
                  ),
                ),
                Expanded(
                  child: _DetailRow(
                    icon: Icons.category,
                    label: 'Tipo',
                    value: _getMaintenanceTypeLabel(maintenanceType),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _DetailRow(
                    icon: Icons.schedule,
                    label: 'Programado',
                    value: formattedScheduledDate,
                  ),
                ),
                if (status == 'completed')
                  Expanded(
                    child: _DetailRow(
                      icon: Icons.check,
                      label: 'Completado',
                      value: formattedCompletedDate,
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _DetailRow(
                    icon: Icons.attach_money,
                    label: 'Estimado',
                    value: '\$${estimatedCost.toStringAsFixed(2)}',
                  ),
                ),
                if (actualCost != null)
                  Expanded(
                    child: _DetailRow(
                      icon: Icons.money,
                      label: 'Real',
                      value: '\$${actualCost.toStringAsFixed(2)}',
                    ),
                  ),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        onTap: () {
          // TODO: Navegar a detalles del mantenimiento
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Detalles de mantenimiento: $assetCode'),
              backgroundColor: Colors.orange,
            ),
          );
        },
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'scheduled':
        return 'PROGRAMADO';
      case 'in_progress':
        return 'EN PROGRESO';
      case 'completed':
        return 'COMPLETADO';
      case 'cancelled':
        return 'CANCELADO';
      default:
        return status.toUpperCase();
    }
  }

  String _getMaintenanceTypeLabel(String type) {
    switch (type) {
      case 'preventive':
        return 'Preventivo';
      case 'corrective':
        return 'Correctivo';
      case 'emergency':
        return 'Emergencia';
      case 'predictive':
        return 'Predictivo';
      default:
        return type;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Icon(icon, size: 12, color: Colors.grey),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
          Expanded(child: Text(
            value,
            style: const TextStyle(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          )),
        ],
      ),
    );
  }
}