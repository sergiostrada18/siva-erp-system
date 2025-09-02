/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer  
/// 📋 Lista de Solicitudes de Logística - SIVA ERP

import 'package:flutter/material.dart';

// Modelo simple para solicitudes
class RequestMock {
  final String id;
  final String type;
  final String title;
  final String status;
  final String requester;
  final DateTime date;
  final String? description;

  RequestMock({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    required this.requester,
    required this.date,
    this.description,
  });
}

class RequestsListPage extends StatefulWidget {
  const RequestsListPage({super.key});

  @override
  State<RequestsListPage> createState() => _RequestsListPageState();
}

class _RequestsListPageState extends State<RequestsListPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Lista de Solicitudes',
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
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Todas'),
            Tab(icon: Icon(Icons.local_gas_station), text: 'Combustible'),
            Tab(icon: Icon(Icons.directions_car), text: 'Vehículos'),
            Tab(icon: Icon(Icons.build), text: 'Equipos'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllRequestsTab(),
                _buildFuelRequestsTab(),
                _buildVehicleRequestsTab(),
                _buildEquipmentRequestsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar solicitudes...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.orange[600]!),
              ),
            ),
            onChanged: (value) {
              // TODO: Implementar búsqueda en tiempo real
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Estado',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'pending', child: Text('Pendiente')),
                    DropdownMenuItem(value: 'approved', child: Text('Aprobado')),
                    DropdownMenuItem(value: 'rejected', child: Text('Rechazado')),
                    DropdownMenuItem(value: 'completed', child: Text('Completado')),
                  ],
                  onChanged: (value) {
                    // TODO: Implementar filtro por estado
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Fecha',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todas')),
                    DropdownMenuItem(value: 'today', child: Text('Hoy')),
                    DropdownMenuItem(value: 'week', child: Text('Esta semana')),
                    DropdownMenuItem(value: 'month', child: Text('Este mes')),
                  ],
                  onChanged: (value) {
                    // TODO: Implementar filtro por fecha
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllRequestsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final allRequests = _getAllMockRequests();

    if (allRequests.isEmpty) {
      return _buildEmptyState(
        'No hay solicitudes registradas',
        'Comienza creando tu primera solicitud',
        Icons.list_alt,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(seconds: 1));
        setState(() => _isLoading = false);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allRequests.length,
        itemBuilder: (context, index) {
          final request = allRequests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildFuelRequestsTab() {
    final fuelRequests = _getFuelMockRequests();
    return _buildRequestsList(fuelRequests, 'solicitudes de combustible');
  }

  Widget _buildVehicleRequestsTab() {
    final vehicleRequests = _getVehicleMockRequests();
    return _buildRequestsList(vehicleRequests, 'solicitudes de vehículos');
  }

  Widget _buildEquipmentRequestsTab() {
    final equipmentRequests = _getEquipmentMockRequests();
    return _buildRequestsList(equipmentRequests, 'solicitudes de equipos');
  }

  Widget _buildRequestsList(List<RequestMock> requests, String type) {
    if (requests.isEmpty) {
      return _buildEmptyState(
        'No hay $type',
        'Las solicitudes aparecerán aquí',
        Icons.inbox,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(seconds: 1));
        setState(() => _isLoading = false);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRequestCard(RequestMock request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showRequestDetails(request),
        borderRadius: BorderRadius.circular(12),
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
                      color: _getRequestTypeColor(request.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getRequestTypeIcon(request.type),
                      color: _getRequestTypeColor(request.type),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${request.id}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'view':
                          _showRequestDetails(request);
                          break;
                        case 'approve':
                          _approveRequest(request);
                          break;
                        case 'reject':
                          _rejectRequest(request);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility, size: 20),
                            SizedBox(width: 8),
                            Text('Ver detalles'),
                          ],
                        ),
                      ),
                      if (request.status == 'pending') ...[
                        const PopupMenuItem(
                          value: 'approve',
                          child: Row(
                            children: [
                              Icon(Icons.check, size: 20, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Aprobar', style: TextStyle(color: Colors.green)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'reject',
                          child: Row(
                            children: [
                              Icon(Icons.close, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Rechazar', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatusChip(request.status),
                  const SizedBox(width: 8),
                  Icon(Icons.person, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      request.requester,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(request.date),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              if (request.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  request.description!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  // Datos mock
  List<RequestMock> _getAllMockRequests() {
    return [
      ..._getFuelMockRequests(),
      ..._getVehicleMockRequests(),
      ..._getEquipmentMockRequests(),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  List<RequestMock> _getFuelMockRequests() {
    return [
      RequestMock(
        id: 'FUEL-001',
        type: 'fuel',
        title: 'Solicitud de Combustible - Proyecto Norte',
        status: 'pending',
        requester: 'Juan Pérez',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        description: 'Solicitud de 500L de diesel para maquinaria pesada',
      ),
      RequestMock(
        id: 'FUEL-002',
        type: 'fuel',
        title: 'Abastecimiento Vehículos - Campo A',
        status: 'approved',
        requester: 'María González',
        date: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Combustible para vehículos livianos del proyecto',
      ),
    ];
  }

  List<RequestMock> _getVehicleMockRequests() {
    return [
      RequestMock(
        id: 'VEH-001',
        type: 'vehicle',
        title: 'Solicitud de Camioneta',
        status: 'pending',
        requester: 'Carlos Rodríguez',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        description: 'Necesito camioneta para transporte de materiales',
      ),
      RequestMock(
        id: 'VEH-002',
        type: 'vehicle',
        title: 'Préstamo de Excavadora',
        status: 'completed',
        requester: 'Ana Martínez',
        date: DateTime.now().subtract(const Duration(days: 2)),
        description: 'Excavadora para trabajos de cimentación',
      ),
    ];
  }

  List<RequestMock> _getEquipmentMockRequests() {
    return [
      RequestMock(
        id: 'EQP-001',
        type: 'equipment',
        title: 'Solicitud de Generador',
        status: 'rejected',
        requester: 'Pedro López',
        date: DateTime.now().subtract(const Duration(hours: 8)),
        description: 'Generador de 50KW para obra temporal',
      ),
      RequestMock(
        id: 'EQP-002',
        type: 'equipment',
        title: 'Herramientas Especializadas',
        status: 'approved',
        requester: 'Laura Sánchez',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        description: 'Taladros y soldadoras para reparaciones',
      ),
    ];
  }

  // Métodos de utilidad
  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'approved':
        return 'Aprobado';
      case 'rejected':
        return 'Rechazado';
      case 'completed':
        return 'Completado';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getRequestTypeColor(String type) {
    switch (type) {
      case 'fuel':
        return Colors.amber;
      case 'vehicle':
        return Colors.blue;
      case 'equipment':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRequestTypeIcon(String type) {
    switch (type) {
      case 'fuel':
        return Icons.local_gas_station;
      case 'vehicle':
        return Icons.directions_car;
      case 'equipment':
        return Icons.build;
      default:
        return Icons.help_outline;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'Hace ${difference.inMinutes} min';
      }
      return 'Hace ${difference.inHours} h';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Métodos de acción
  void _showRequestDetails(RequestMock request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_getRequestTypeIcon(request.type), color: _getRequestTypeColor(request.type)),
            const SizedBox(width: 8),
            Expanded(child: Text(request.title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('ID:', request.id),
            _buildDetailRow('Tipo:', request.type.toUpperCase()),
            _buildDetailRow('Estado:', _getStatusLabel(request.status)),
            _buildDetailRow('Solicitante:', request.requester),
            _buildDetailRow('Fecha:', _formatDate(request.date)),
            if (request.description != null) ...[
              const SizedBox(height: 8),
              const Text(
                'Descripción:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(request.description!),
            ],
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
                      'Datos de demostración para interfaz de usuario',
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
            child: const Text('Cerrar'),
          ),
          if (request.status == 'pending') ...[
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                _approveRequest(request);
              },
              icon: const Icon(Icons.check),
              label: const Text('Aprobar'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _approveRequest(RequestMock request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aprobar Solicitud'),
        content: Text('¿Aprobar la solicitud ${request.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Aprobación de solicitudes - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Aprobar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _rejectRequest(RequestMock request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechazar Solicitud'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('¿Rechazar la solicitud ${request.id}?'),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Motivo del rechazo',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rechazo de solicitudes - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rechazar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
