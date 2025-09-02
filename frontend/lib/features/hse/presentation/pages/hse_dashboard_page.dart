/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 🛡️ Dashboard HSE (Health, Safety & Environment)
/// 
/// Panel principal de gestión de seguridad, salud y medio ambiente
/// con métricas de incidentes, equipos de protección y entrenamientos.

import 'package:flutter/material.dart';

/// Dashboard principal del módulo HSE
class HSEDashboardPage extends StatefulWidget {
  const HSEDashboardPage({super.key});

  @override
  State<HSEDashboardPage> createState() => _HSEDashboardPageState();
}

class _HSEDashboardPageState extends State<HSEDashboardPage> {
  @override
  void initState() {
    super.initState();
    _loadHSEData();
  }

  /// Carga los datos del dashboard HSE
  void _loadHSEData() {
    // TODO: Implementar carga de datos cuando se tengan los BLoCs HSE
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () async => _loadHSEData(),
        child: _buildDashboard(),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  /// Construye la AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Dashboard HSE'),
      backgroundColor: Colors.green.shade700,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          onPressed: () => _navigateToIncidents(),
          icon: const Icon(Icons.warning),
          tooltip: 'Incidentes',
        ),
        IconButton(
          onPressed: () => _navigateToTrainings(),
          icon: const Icon(Icons.school),
          tooltip: 'Entrenamientos',
        ),
        IconButton(
          onPressed: _loadHSEData,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar',
        ),
      ],
    );
  }

  /// Construye el dashboard principal
  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indicadores de seguridad
          _buildSafetyIndicators(),
          const SizedBox(height: 24),
          
          // Métricas principales
          _buildMainMetrics(),
          const SizedBox(height: 24),
          
          // Incidentes recientes
          _buildRecentIncidents(),
          const SizedBox(height: 24),
          
          // Estado de EPP
          _buildPPEStatus(),
          const SizedBox(height: 24),
          
          // Entrenamientos pendientes
          _buildPendingTrainings(),
          const SizedBox(height: 24),
          
          // Acciones rápidas
          _buildQuickActions(),
        ],
      ),
    );
  }

  /// Indicadores de seguridad principales
  Widget _buildSafetyIndicators() {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Colors.green.shade700,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Estado de Seguridad',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: _buildSafetyCard(
                    'Días sin Incidentes',
                    '45',
                    Icons.calendar_today,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSafetyCard(
                    'Nivel de Riesgo',
                    'BAJO',
                    Icons.trending_down,
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una tarjeta de indicador de seguridad
  Widget _buildSafetyCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Métricas principales
  Widget _buildMainMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Métricas HSE',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildMetricCard(
              'Incidentes',
              '2',
              'Este mes',
              Icons.warning_amber,
              Colors.orange,
              onTap: () => _navigateToIncidents(),
            ),
            _buildMetricCard(
              'EPP Asignados',
              '85%',
              'Cobertura',
              Icons.security,
              Colors.blue,
              onTap: () => _navigateToPPE(),
            ),
            _buildMetricCard(
              'Entrenamientos',
              '12',
              'Programados',
              Icons.school,
              Colors.purple,
              onTap: () => _navigateToTrainings(),
            ),
            _buildMetricCard(
              'Inspecciones',
              '5',
              'Pendientes',
              Icons.checklist,
              Colors.teal,
              onTap: () => _navigateToInspections(),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de métrica
  Widget _buildMetricCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Incidentes recientes
  Widget _buildRecentIncidents() {
    final recentIncidents = [
      _MockIncident(
        id: '1',
        title: 'Resbalón en área de producción',
        severity: 'Menor',
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Investigando',
      ),
      _MockIncident(
        id: '2',
        title: 'Derrame menor de químicos',
        severity: 'Medio',
        date: DateTime.now().subtract(const Duration(days: 5)),
        status: 'Cerrado',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Incidentes Recientes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToIncidents(),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        if (recentIncidents.isEmpty)
          _buildEmptyState('No hay incidentes recientes', Icons.verified)
        else
          ...recentIncidents.map((incident) => _buildIncidentCard(incident)),
      ],
    );
  }

  /// Construye una tarjeta de incidente
  Widget _buildIncidentCard(_MockIncident incident) {
    final severityColor = _getSeverityColor(incident.severity);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: severityColor.withOpacity(0.1),
          child: Icon(
            Icons.warning,
            color: severityColor,
          ),
        ),
        title: Text(
          incident.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Severidad: ${incident.severity}'),
            Text('Estado: ${incident.status}'),
            Text(_formatDate(incident.date)),
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: () => _navigateToIncidentDetail(incident.id),
      ),
    );
  }

  /// Estado de EPP (Equipos de Protección Personal)
  Widget _buildPPEStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Estado de EPP',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToPPE(),
              child: const Text('Gestionar'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildPPECard('Cascos', 45, 50, Colors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPPECard('Guantes', 38, 40, Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPPECard('Botas', 42, 50, Colors.orange),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de EPP
  Widget _buildPPECard(String type, int assigned, int total, Color color) {
    final percentage = (assigned / total * 100).round();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(Icons.security, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              type,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$assigned/$total',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: assigned / total,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            const SizedBox(height: 4),
            Text(
              '$percentage%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Entrenamientos pendientes
  Widget _buildPendingTrainings() {
    final pendingTrainings = [
      _MockTraining(
        title: 'Manejo seguro de químicos',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        participants: 8,
      ),
      _MockTraining(
        title: 'Procedimientos de emergencia',
        dueDate: DateTime.now().add(const Duration(days: 7)),
        participants: 15,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Entrenamientos Programados',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToTrainings(),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        ...pendingTrainings.map((training) => _buildTrainingCard(training)),
      ],
    );
  }

  /// Construye una tarjeta de entrenamiento
  Widget _buildTrainingCard(_MockTraining training) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.purple,
          child: Icon(Icons.school, color: Colors.white),
        ),
        title: Text(
          training.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${training.participants} participantes'),
            Text('Fecha: ${_formatDate(training.dueDate)}'),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _navigateToTrainingDetail(training.title),
      ),
    );
  }

  /// Acciones rápidas
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acciones Rápidas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildQuickActionCard(
              'Reportar Incidente',
              Icons.report,
              Colors.red,
              () => _navigateToReportIncident(),
            ),
            _buildQuickActionCard(
              'Nueva Inspección',
              Icons.checklist,
              Colors.blue,
              () => _navigateToCreateInspection(),
            ),
            _buildQuickActionCard(
              'Asignar EPP',
              Icons.assignment_ind,
              Colors.green,
              () => _navigateToAssignPPE(),
            ),
            _buildQuickActionCard(
              'Programar Entrenamiento',
              Icons.event,
              Colors.purple,
              () => _navigateToScheduleTraining(),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de acción rápida
  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Estado vacío genérico
  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              icon,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el FAB
  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _navigateToReportIncident(),
      backgroundColor: Colors.red,
      icon: const Icon(Icons.report),
      label: const Text('Reportar Incidente'),
    );
  }

  // ========================================
  // MÉTODOS DE NAVEGACIÓN
  // ========================================

  void _navigateToIncidents() {
    Navigator.of(context).pushNamed('/hse/incidents');
  }

  void _navigateToIncidentDetail(String id) {
    Navigator.of(context).pushNamed('/hse/incidents/$id');
  }

  void _navigateToReportIncident() {
    Navigator.of(context).pushNamed('/hse/incidents/report');
  }

  void _navigateToPPE() {
    Navigator.of(context).pushNamed('/hse/ppe');
  }

  void _navigateToAssignPPE() {
    Navigator.of(context).pushNamed('/hse/ppe/assign');
  }

  void _navigateToTrainings() {
    Navigator.of(context).pushNamed('/hse/trainings');
  }

  void _navigateToTrainingDetail(String title) {
    Navigator.of(context).pushNamed('/hse/trainings/detail');
  }

  void _navigateToScheduleTraining() {
    Navigator.of(context).pushNamed('/hse/trainings/schedule');
  }

  void _navigateToInspections() {
    Navigator.of(context).pushNamed('/hse/inspections');
  }

  void _navigateToCreateInspection() {
    Navigator.of(context).pushNamed('/hse/inspections/create');
  }

  // ========================================
  // MÉTODOS UTILITARIOS
  // ========================================

  /// Obtiene el color según la severidad
  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'alta':
      case 'crítica':
        return Colors.red;
      case 'media':
      case 'medio':
        return Colors.orange;
      case 'baja':
      case 'menor':
        return Colors.yellow.shade700;
      default:
        return Colors.grey;
    }
  }

  /// Formatea fecha
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// ========================================
// CLASES MOCK (TEMPORAL)
// ========================================

class _MockIncident {
  final String id;
  final String title;
  final String severity;
  final DateTime date;
  final String status;

  _MockIncident({
    required this.id,
    required this.title,
    required this.severity,
    required this.date,
    required this.status,
  });
}

class _MockTraining {
  final String title;
  final DateTime dueDate;
  final int participants;

  _MockTraining({
    required this.title,
    required this.dueDate,
    required this.participants,
  });
}
