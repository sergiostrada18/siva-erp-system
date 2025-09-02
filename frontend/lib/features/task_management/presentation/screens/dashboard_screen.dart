import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';
import 'dart:math';

/// Pantalla principal del Dashboard con métricas y KPIs
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  void _loadDashboardData() {
    context.read<TaskBloc>().add(LoadDashboardData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard SIVA ERP'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is TaskError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar el dashboard',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadDashboardData,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          // Mock data para demostración
          final dashboardData = _getMockDashboardData();
          
          return RefreshIndicator(
            onRefresh: () async => _loadDashboardData(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(),
                  const SizedBox(height: 24),
                  _buildKPICards(dashboardData),
                  const SizedBox(height: 24),
                  _buildChartSection(dashboardData),
                  const SizedBox(height: 24),
                  _buildRecentActivity(),
                  const SizedBox(height: 24),
                  _buildQuickActions(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final hour = DateTime.now().hour;
    String greeting = 'Buenos días';
    if (hour >= 12 && hour < 18) greeting = 'Buenas tardes';
    if (hour >= 18) greeting = 'Buenas noches';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, Usuario',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Resumen de actividades de hoy',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.dashboard,
            color: Colors.white,
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildKPICards(Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Indicadores Clave',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildKPICard(
              title: 'Tareas Activas',
              value: data['activeTasks'].toString(),
              icon: Icons.assignment,
              color: Colors.blue,
              trend: data['tasksTrend'],
            ),
            _buildKPICard(
              title: 'Completadas Hoy',
              value: data['completedToday'].toString(),
              icon: Icons.check_circle,
              color: Colors.green,
              trend: data['completedTrend'],
            ),
            _buildKPICard(
              title: 'Vencidas',
              value: data['overdueTasks'].toString(),
              icon: Icons.warning,
              color: Colors.red,
              trend: data['overdueTrend'],
            ),
            _buildKPICard(
              title: 'Eficiencia',
              value: '${data['efficiency']}%',
              icon: Icons.trending_up,
              color: Colors.purple,
              trend: data['efficiencyTrend'],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKPICard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double trend,
  }) {
    final isPositive = trend >= 0;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? Colors.green : Colors.red,
                  size: 20,
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${isPositive ? '+' : ''}${trend.toStringAsFixed(1)}%',
              style: TextStyle(
                color: isPositive ? Colors.green : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Análisis Visual',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTaskDistributionChart(data['taskDistribution']),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildProgressChart(data['weeklyProgress']),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTaskDistributionChart(Map<String, int> distribution) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribución de Tareas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: _buildSimplePieChart(distribution),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimplePieChart(Map<String, int> data) {
    final total = data.values.fold<int>(0, (sum, value) => sum + value);
    if (total == 0) return const Center(child: Text('Sin datos'));

    final colors = [Colors.blue, Colors.green, Colors.orange, Colors.red, Colors.purple];
    
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _PieChartPainter(data, colors),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.entries.map((entry) {
              final index = data.keys.toList().indexOf(entry.key);
              final percentage = (entry.value / total * 100).round();
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${entry.key} ($percentage%)',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressChart(List<int> weeklyData) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progreso Semanal',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: _buildSimpleBarChart(weeklyData),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleBarChart(List<int> data) {
    final maxValue = data.isEmpty ? 0 : data.reduce(max);
    if (maxValue == 0) return const Center(child: Text('Sin datos'));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: data.asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;
        final height = (value / maxValue) * 100;
        
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ['L', 'M', 'X', 'J', 'V', 'S', 'D'][index],
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentActivity() {
    final activities = [
      {'type': 'task_completed', 'message': 'Tarea "Inspección mensual" completada', 'time': '2 min'},
      {'type': 'task_assigned', 'message': 'Nueva tarea asignada: "Mantenimiento bomba"', 'time': '15 min'},
      {'type': 'escalation', 'message': 'Tarea escalada a supervisor', 'time': '1 h'},
      {'type': 'approval', 'message': 'Solicitud de aprobación pendiente', 'time': '2 h'},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Actividad Reciente',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Ver todo'),
                ),
              ],
            ),
            const Divider(),
            ...activities.map((activity) => _buildActivityItem(activity)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(Map<String, String> activity) {
    IconData icon;
    Color color;
    
    switch (activity['type']) {
      case 'task_completed':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case 'task_assigned':
        icon = Icons.assignment;
        color = Colors.blue;
        break;
      case 'escalation':
        icon = Icons.trending_up;
        color = Colors.orange;
        break;
      case 'approval':
        icon = Icons.approval;
        color = Colors.purple;
        break;
      default:
        icon = Icons.info;
        color = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              activity['message']!,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            activity['time']!,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones Rápidas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildQuickActionButton(
                  icon: Icons.add_task,
                  label: 'Nueva Tarea',
                  onTap: () {},
                ),
                _buildQuickActionButton(
                  icon: Icons.search,
                  label: 'Buscar',
                  onTap: () {},
                ),
                _buildQuickActionButton(
                  icon: Icons.analytics,
                  label: 'Reportes',
                  onTap: () {},
                ),
                _buildQuickActionButton(
                  icon: Icons.settings,
                  label: 'Configurar',
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getMockDashboardData() {
    return {
      'activeTasks': 42,
      'completedToday': 8,
      'overdueTasks': 3,
      'efficiency': 87,
      'tasksTrend': 5.2,
      'completedTrend': 12.8,
      'overdueTrend': -2.1,
      'efficiencyTrend': 3.5,
      'taskDistribution': {
        'Pendientes': 15,
        'En Progreso': 27,
        'Completadas': 185,
        'Vencidas': 3,
      },
      'weeklyProgress': [12, 18, 15, 22, 19, 8, 5],
    };
  }
}

// Painter personalizado para gráfico de pastel simple
class _PieChartPainter extends CustomPainter {
  final Map<String, int> data;
  final List<Color> colors;

  _PieChartPainter(this.data, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;
    final total = data.values.fold<int>(0, (sum, value) => sum + value);
    
    if (total == 0) return;

    double startAngle = -pi / 2;
    
    data.entries.forEach((entry) {
      final index = data.keys.toList().indexOf(entry.key);
      final sweepAngle = (entry.value / total) * 2 * pi;
      
      final paint = Paint()
        ..color = colors[index % colors.length]
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      startAngle += sweepAngle;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
