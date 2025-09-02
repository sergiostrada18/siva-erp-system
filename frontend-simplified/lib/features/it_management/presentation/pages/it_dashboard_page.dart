// 🖥️ IT Management Dashboard - Dashboard Principal IT
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../utils/constants.dart';
import '../../../../utils/storage_util.dart';
import 'it_assets_page.dart';
import 'it_tickets_page.dart';
import 'it_maintenance_page.dart';
import 'it_consumables_page.dart';
import 'it_knowledge_base_page.dart';

class ITDashboardPage extends StatefulWidget {
  const ITDashboardPage({Key? key}) : super(key: key);

  @override
  State<ITDashboardPage> createState() => _ITDashboardPageState();
}

class _ITDashboardPageState extends State<ITDashboardPage> {
  bool _isLoading = true;
  Map<String, dynamic> _dashboardData = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      // Cargar datos del dashboard
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/it/dashboard/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _dashboardData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error al cargar dashboard: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🖥️ Dashboard IT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : _buildDashboard(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar el dashboard',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadDashboardData,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título principal
            Text(
              'Panel de Control IT',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Tarjetas de estadísticas
            _buildStatsGrid(),
            const SizedBox(height: 24),

            // Acciones rápidas
            Text(
              'Acciones Rápidas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildQuickActions(),
            const SizedBox(height: 24),

            // Módulos IT
            Text(
              'Módulos de Gestión',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildModuleGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = _dashboardData['stats'] ?? {};
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Activos IT',
          '${stats['total_assets'] ?? '0'}',
          Icons.computer,
          Colors.blue,
        ),
        _buildStatCard(
          'Tickets Abiertos',
          '${stats['open_tickets'] ?? '0'}',
          Icons.support_agent,
          Colors.orange,
        ),
        _buildStatCard(
          'Mantenimientos',
          '${stats['pending_maintenance'] ?? '0'}',
          Icons.build,
          Colors.purple,
        ),
        _buildStatCard(
          'Consumibles',
          '${stats['low_stock_items'] ?? '0'}',
          Icons.inventory,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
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
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _navigateToTickets(isNew: true),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo Ticket'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _navigateToAssets(isNew: true),
            icon: const Icon(Icons.computer),
            label: const Text('Nuevo Activo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModuleGrid() {
    final modules = [
      {
        'title': 'Activos IT',
        'subtitle': 'Gestión de equipos y dispositivos',
        'icon': Icons.computer,
        'color': Colors.blue,
        'route': '/dashboard/it-management',
      },
      {
        'title': 'Tickets',
        'subtitle': 'Incidencias y requerimientos',
        'icon': Icons.support_agent,
        'color': Colors.orange,
        'route': '/dashboard/it-management',
      },
      {
        'title': 'Mantenimientos',
        'subtitle': 'Programación y seguimiento',
        'icon': Icons.build,
        'color': Colors.purple,
        'route': '/dashboard/it-management',
      },
      {
        'title': 'Consumibles',
        'subtitle': 'Inventario de consumibles IT',
        'icon': Icons.inventory,
        'color': Colors.red,
        'route': '/dashboard/it-management',
      },
      {
        'title': 'Base de Conocimiento',
        'subtitle': 'Artículos y documentación',
        'icon': Icons.school,
        'color': Colors.indigo,
        'route': '/dashboard/it-management',
      },
      {
        'title': 'Reportes',
        'subtitle': 'Análisis y estadísticas',
        'icon': Icons.analytics,
        'color': Colors.teal,
        'route': '/dashboard/it-management',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final module = modules[index];
        return _buildModuleCard(module);
      },
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> module) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _navigateToModule(module['title']);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                module['icon'],
                size: 40,
                color: module['color'],
              ),
              const SizedBox(height: 8),
              Text(
                module['title'],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                module['subtitle'],
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Métodos de navegación
  void _navigateToModule(String moduleName) {
    switch (moduleName) {
      case 'Activos IT':
        _navigateToAssets();
        break;
      case 'Tickets':
        _navigateToTickets();
        break;
      case 'Mantenimientos':
        _navigateToMaintenance();
        break;
      case 'Consumibles':
        _navigateToConsumables();
        break;
      case 'Base de Conocimiento':
        _navigateToKnowledgeBase();
        break;
      case 'Reportes':
        _navigateToReports();
        break;
    }
  }

  void _navigateToAssets({bool isNew = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ITAssetsPage(openNewForm: isNew),
      ),
    );
  }

  void _navigateToTickets({bool isNew = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ITTicketsPage(),
      ),
    );
  }

  void _navigateToMaintenance() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ITMaintenancePage(),
      ),
    );
  }

  void _navigateToConsumables() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ITConsumablesPage(),
      ),
    );
  }

  void _navigateToKnowledgeBase() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ITKnowledgeBasePage(),
      ),
    );
  }

  void _navigateToReports() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📊 Módulo de Reportes en desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
