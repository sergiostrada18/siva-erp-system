/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer  
/// 📊 Reportes de Logística - SIVA ERP

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Modelo simple para reportes
class ReportMock {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> parameters;

  ReportMock({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.parameters,
  });
}

class StatisticMock {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;

  StatisticMock({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.trend,
  });
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedDateRange = '30'; // días

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Reportes de Logística',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.analytics), text: 'Estadísticas'),
            Tab(icon: Icon(Icons.description), text: 'Reportes'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Gráficos'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildDateRangeSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStatisticsTab(),
                _buildReportsTab(),
                _buildChartsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Icon(Icons.date_range, color: Colors.grey[600]),
          const SizedBox(width: 8),
          const Text(
            'Período:',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedDateRange,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: const [
                DropdownMenuItem(value: '7', child: Text('Últimos 7 días')),
                DropdownMenuItem(value: '30', child: Text('Últimos 30 días')),
                DropdownMenuItem(value: '90', child: Text('Últimos 3 meses')),
                DropdownMenuItem(value: '365', child: Text('Último año')),
                DropdownMenuItem(value: 'custom', child: Text('Personalizado')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedDateRange = value!;
                });
                _loadData();
              },
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[700],
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsTab() {
    final statistics = _getStatisticsMock();

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen Ejecutivo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: statistics.length,
              itemBuilder: (context, index) {
                final stat = statistics[index];
                return _buildStatCard(stat);
              },
            ),
            const SizedBox(height: 24),
            _buildQuickInsights(),
            const SizedBox(height: 24),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(StatisticMock stat) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              stat.color.withValues(alpha: 0.1),
              stat.color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: stat.color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      stat.icon,
                      color: stat.color,
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  if (stat.trend != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        stat.trend!,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                stat.value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickInsights() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.orange[700]),
                const SizedBox(width: 8),
                const Text(
                  'Insights Rápidos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInsightItem(
              Icons.trending_up,
              'Aumento del 15% en solicitudes de combustible',
              Colors.green,
            ),
            _buildInsightItem(
              Icons.warning,
              '3 vehículos requieren mantenimiento preventivo',
              Colors.orange,
            ),
            _buildInsightItem(
              Icons.check_circle,
              '98% de satisfacción en solicitudes aprobadas',
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: Colors.grey[700]),
                const SizedBox(width: 8),
                const Text(
                  'Actividad Reciente',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              'Solicitud FUEL-001 aprobada',
              'Hace 2 horas',
              Icons.check_circle,
              Colors.green,
            ),
            _buildActivityItem(
              'Nuevo vehículo VEH-125 agregado',
              'Hace 4 horas',
              Icons.add_circle,
              Colors.blue,
            ),
            _buildActivityItem(
              'Mantenimiento completado EQP-089',
              'Hace 1 día',
              Icons.build_circle,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    String title,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportsTab() {
    final reports = _getReportsMock();

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reportes Disponibles',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3,
              ),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                return _buildReportCard(report);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(ReportMock report) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _generateReport(report),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: report.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  report.icon,
                  color: report.color,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      children: report.parameters.map((param) {
                        return Chip(
                          label: Text(
                            param,
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: Colors.grey[200],
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  IconButton(
                    onPressed: () => _generateReport(report),
                    icon: const Icon(Icons.file_download),
                    tooltip: 'Generar reporte',
                  ),
                  IconButton(
                    onPressed: () => _previewReport(report),
                    icon: const Icon(Icons.visibility),
                    tooltip: 'Vista previa',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartsTab() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Análisis Visual',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _buildChartCard(
              'Solicitudes por Tipo',
              'Distribución de solicitudes en el período seleccionado',
              Icons.pie_chart,
              Colors.blue,
            ),
            const SizedBox(height: 16),
            _buildChartCard(
              'Tendencia de Consumo',
              'Evolución del consumo de combustible por mes',
              Icons.show_chart,
              Colors.green,
            ),
            const SizedBox(height: 16),
            _buildChartCard(
              'Utilización de Vehículos',
              'Porcentaje de uso de la flota vehicular',
              Icons.bar_chart,
              Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildChartCard(
              'Costos por Departamento',
              'Análisis de gastos logísticos por área',
              Icons.donut_small,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showChart(title),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.show_chart,
                        size: 48,
                        color: color.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gráfico simulado',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Datos mock
  List<StatisticMock> _getStatisticsMock() {
    return [
      StatisticMock(
        label: 'Solicitudes Activas',
        value: '45',
        icon: Icons.assignment,
        color: Colors.blue,
        trend: '+12%',
      ),
      StatisticMock(
        label: 'Vehículos en Uso',
        value: '28/35',
        icon: Icons.directions_car,
        color: Colors.green,
        trend: '+5%',
      ),
      StatisticMock(
        label: 'Combustible (L)',
        value: '2,450',
        icon: Icons.local_gas_station,
        color: Colors.orange,
        trend: '+15%',
      ),
      StatisticMock(
        label: 'Mantenimientos',
        value: '12',
        icon: Icons.build,
        color: Colors.purple,
        trend: '-3%',
      ),
      StatisticMock(
        label: 'Aprobaciones Pendientes',
        value: '8',
        icon: Icons.pending_actions,
        color: Colors.red,
      ),
      StatisticMock(
        label: 'Equipos Disponibles',
        value: '156',
        icon: Icons.inventory,
        color: Colors.teal,
      ),
    ];
  }

  List<ReportMock> _getReportsMock() {
    return [
      ReportMock(
        name: 'Reporte de Combustible',
        description: 'Consumo y costos de combustible por período',
        icon: Icons.local_gas_station,
        color: Colors.amber,
        parameters: ['Fecha', 'Tipo combustible', 'Vehículo'],
      ),
      ReportMock(
        name: 'Utilización de Flota',
        description: 'Análisis de uso y rendimiento de vehículos',
        icon: Icons.directions_car,
        color: Colors.blue,
        parameters: ['Período', 'Tipo vehículo', 'Conductor'],
      ),
      ReportMock(
        name: 'Mantenimientos Realizados',
        description: 'Historial y costos de mantenimiento',
        icon: Icons.build,
        color: Colors.orange,
        parameters: ['Fecha', 'Tipo', 'Costo'],
      ),
      ReportMock(
        name: 'Solicitudes por Departamento',
        description: 'Distribución de solicitudes por área',
        icon: Icons.apartment,
        color: Colors.green,
        parameters: ['Departamento', 'Estado', 'Tipo'],
      ),
      ReportMock(
        name: 'Análisis de Costos',
        description: 'Desglose detallado de gastos logísticos',
        icon: Icons.attach_money,
        color: Colors.purple,
        parameters: ['Categoría', 'Centro de costo', 'Período'],
      ),
    ];
  }

  // Métodos de acción
  Future<void> _refreshData() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  void _loadData() {
    // Simulación de carga de datos
  }

  void _generateReport(ReportMock report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(report.icon, color: report.color),
            const SizedBox(width: 8),
            Expanded(child: Text(report.name)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report.description),
            const SizedBox(height: 16),
            const Text(
              'Configurar parámetros:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...report.parameters.map((param) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: param,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue[600], size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Generación de reportes - En desarrollo',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _showGenerationProgress();
            },
            icon: const Icon(Icons.file_download),
            label: const Text('Generar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: report.color,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _previewReport(ReportMock report) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Vista previa de ${report.name} - En desarrollo'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showChart(String chartTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(chartTitle),
        content: Container(
          width: 300,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bar_chart,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'Gráfico interactivo',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'En desarrollo',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Exportar gráfico - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Exportar'),
          ),
        ],
      ),
    );
  }

  void _showGenerationProgress() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('Generando reporte...'),
            const SizedBox(height: 8),
            Text(
              'Esto puede tomar unos momentos',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );

    // Simular generación
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte generado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    });
  }
}
