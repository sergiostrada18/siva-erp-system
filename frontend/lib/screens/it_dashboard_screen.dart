import 'package:flutter/material.dart';
import '../services/it_service.dart';

class ITDashboardScreen extends StatefulWidget {
  const ITDashboardScreen({super.key});

  @override
  State<ITDashboardScreen> createState() => _ITDashboardScreenState();
}

class _ITDashboardScreenState extends State<ITDashboardScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final data = await ITService.getDashboardStats();
      
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(),
          _buildTabs(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDashboardTab(),
                _buildTicketsTab(),
                _buildAssetsTab(),
                _buildReportsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service Desk - Gestión IT',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sistema de gestión de servicios IT inspirado en BMC Remedy',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _showCreateTicketDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo Ticket'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _loadDashboardData,
            icon: _isLoading 
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue[800],
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: Colors.blue[800],
        tabs: const [
          Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
          Tab(icon: Icon(Icons.support_agent), text: 'Tickets'),
          Tab(icon: Icon(Icons.computer), text: 'Activos'),
          Tab(icon: Icon(Icons.analytics), text: 'Reportes'),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildQuickStats(),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildMyTickets()),
              const SizedBox(width: 16),
              Expanded(child: _buildRecentActivity()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.8,
      children: [
        _buildStatCard(
          'Tickets Abiertos',
          _dashboardData?['open_tickets']?.toString() ?? '12',
          Icons.assignment,
          Colors.orange,
          'Alto: 3, Medio: 5, Bajo: 4',
        ),
        _buildStatCard(
          'Tickets Asignados',
          _dashboardData?['assigned_tickets']?.toString() ?? '8',
          Icons.person_pin,
          Colors.blue,
          'Pendientes de atención',
        ),
        _buildStatCard(
          'Resueltos Hoy',
          _dashboardData?['resolved_today']?.toString() ?? '5',
          Icons.check_circle,
          Colors.green,
          'SLA cumplido: 95%',
        ),
        _buildStatCard(
          'Alertas Sistema',
          _dashboardData?['system_alerts']?.toString() ?? '2',
          Icons.warning,
          Colors.red,
          'Requieren atención',
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyTickets() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Mis Tickets',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _tabController.index = 1,
                  child: const Text('Ver todos'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTicketItem('INC001234', 'Problema con impresora', 'Alto', Colors.red),
            _buildTicketItem('REQ001235', 'Instalación software', 'Medio', Colors.orange),
            _buildTicketItem('INC001236', 'Conexión VPN lenta', 'Bajo', Colors.yellow),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketItem(String id, String title, String priority, Color priorityColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: priorityColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(
              priority,
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: priorityColor.withValues(alpha: 0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actividad Reciente',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildActivityItem('Ticket INC001234 asignado', '5 min ago', Icons.assignment),
            _buildActivityItem('Activo LAP001 actualizado', '15 min ago', Icons.computer),
            _buildActivityItem('Ticket REQ001235 resuelto', '1 hour ago', Icons.check_circle),
            _buildActivityItem('Nuevo usuario creado', '2 hours ago', Icons.person_add),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String activity, String time, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              activity,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketsTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTicketFilters(),
          const SizedBox(height: 16),
          Expanded(child: _buildTicketsList()),
        ],
      ),
    );
  }

  Widget _buildTicketFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar tickets...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: 'Todos',
              items: ['Todos', 'Abiertos', 'En Progreso', 'Resueltos', 'Cerrados']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: 'Todas',
              items: ['Todas', 'Alto', 'Medio', 'Bajo']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketsList() {
    return Card(
      child: SingleChildScrollView(
        child: DataTable(
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Título')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Prioridad')),
            DataColumn(label: Text('Asignado')),
            DataColumn(label: Text('Creado')),
            DataColumn(label: Text('Acciones')),
          ],
          rows: [
            _buildTicketRow('INC001234', 'Problema con impresora HP', 'Abierto', 'Alto', 'Juan Pérez', '2024-01-15'),
            _buildTicketRow('REQ001235', 'Instalación Office 365', 'En Progreso', 'Medio', 'María García', '2024-01-14'),
            _buildTicketRow('INC001236', 'VPN no conecta', 'Abierto', 'Bajo', 'Carlos López', '2024-01-13'),
          ],
        ),
      ),
    );
  }

  DataRow _buildTicketRow(String id, String title, String status, String priority, String assignee, String created) {
    Color statusColor = status == 'Abierto' ? Colors.red : status == 'En Progreso' ? Colors.orange : Colors.green;
    Color priorityColor = priority == 'Alto' ? Colors.red : priority == 'Medio' ? Colors.orange : Colors.green;
    
    return DataRow(
      cells: [
        DataCell(
          Text(
            id,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
        DataCell(Text(title)),
        DataCell(
          Chip(
            label: Text(status, style: const TextStyle(fontSize: 12)),
            backgroundColor: statusColor.withValues(alpha: 0.2),
          ),
        ),
        DataCell(
          Chip(
            label: Text(priority, style: const TextStyle(fontSize: 12)),
            backgroundColor: priorityColor.withValues(alpha: 0.2),
          ),
        ),
        DataCell(Text(assignee)),
        DataCell(Text(created)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 16),
                onPressed: () => _editTicket(id),
              ),
              IconButton(
                icon: const Icon(Icons.visibility, size: 16),
                onPressed: () => _viewTicket(id),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssetsTab() {
    return const Center(
      child: Text('Gestión de Activos IT - En desarrollo'),
    );
  }

  Widget _buildReportsTab() {
    return const Center(
      child: Text('Reportes y Análisis - En desarrollo'),
    );
  }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  void _showCreateTicketDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Nuevo Ticket'),
        content: const Text('Funcionalidad de creación de tickets en desarrollo'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _editTicket(String id) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editando ticket $id')),
    );
  }

  void _viewTicket(String id) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Visualizando ticket $id')),
    );
  }
}
