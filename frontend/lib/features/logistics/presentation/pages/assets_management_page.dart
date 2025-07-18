library logistics_assets_management_page;

/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer  
/// 🚛 Gestión de Activos de Logística - SIVA ERP

import 'package:flutter/material.dart';

// Modelos simples para la UI
class VehicleMock {
  final String id;
  final String name;
  final String brand;
  final String model;
  final String plate;
  final String status;
  final String? location;
  final String? type;
  final double? fuelCapacity;

  VehicleMock({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    required this.plate,
    required this.status,
    this.location,
    this.type,
    this.fuelCapacity,
  });
}

class AssetMock {
  final String id;
  final String name;
  final String code;
  final String type;
  final String status;
  final String? location;
  final String? description;

  AssetMock({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.status,
    this.location,
    this.description,
  });
}

class AssetsManagementPage extends StatefulWidget {
  const AssetsManagementPage({super.key});

  @override
  State<AssetsManagementPage> createState() => _AssetsManagementPageState();
}

class _AssetsManagementPageState extends State<AssetsManagementPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
          'Gestión de Activos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.directions_car), text: 'Vehículos'),
            Tab(icon: Icon(Icons.build), text: 'Equipos'),
            Tab(icon: Icon(Icons.inventory_2), text: 'Otros Activos'),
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
                _buildVehiclesTab(),
                _buildEquipmentTab(),
                _buildOtherAssetsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAssetDialog(),
        backgroundColor: Colors.green[600],
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Activo'),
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
              hintText: 'Buscar activos...',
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
                borderSide: BorderSide(color: Colors.green[600]!),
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
                    DropdownMenuItem(value: 'available', child: Text('Disponible')),
                    DropdownMenuItem(value: 'in_use', child: Text('En Uso')),
                    DropdownMenuItem(value: 'maintenance', child: Text('Mantenimiento')),
                    DropdownMenuItem(value: 'out_of_service', child: Text('Fuera de Servicio')),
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
                    labelText: 'Ubicación',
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
                    DropdownMenuItem(value: 'almacen', child: Text('Almacén')),
                    DropdownMenuItem(value: 'campo', child: Text('Campo')),
                    DropdownMenuItem(value: 'taller', child: Text('Taller')),
                  ],
                  onChanged: (value) {
                    // TODO: Implementar filtro por ubicación
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final mockVehicles = _getMockVehicles();

    if (mockVehicles.isEmpty) {
      return _buildEmptyState(
        'No hay vehículos registrados',
        'Comienza agregando tu primer vehículo',
        Icons.directions_car,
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
        itemCount: mockVehicles.length,
        itemBuilder: (context, index) {
          final vehicle = mockVehicles[index];
          return _buildVehicleCard(vehicle);
        },
      ),
    );
  }

  Widget _buildEquipmentTab() {
    final mockEquipment = _getMockEquipment();

    if (mockEquipment.isEmpty) {
      return _buildEmptyState(
        'No hay equipos registrados',
        'Comienza agregando tu primer equipo',
        Icons.build,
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
        itemCount: mockEquipment.length,
        itemBuilder: (context, index) {
          final asset = mockEquipment[index];
          return _buildAssetCard(asset);
        },
      ),
    );
  }

  Widget _buildOtherAssetsTab() {
    final mockAssets = _getMockOtherAssets();

    if (mockAssets.isEmpty) {
      return _buildEmptyState(
        'No hay otros activos registrados',
        'Comienza agregando tu primer activo',
        Icons.inventory_2,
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
        itemCount: mockAssets.length,
        itemBuilder: (context, index) {
          final asset = mockAssets[index];
          return _buildAssetCard(asset);
        },
      ),
    );
  }

  Widget _buildVehicleCard(VehicleMock vehicle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showVehicleDetails(vehicle),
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
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.directions_car,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicle.brand} ${vehicle.model}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Placa: ${vehicle.plate}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editVehicle(vehicle);
                          break;
                        case 'delete':
                          _deleteVehicle(vehicle);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Eliminar', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatusChip(vehicle.status),
                  const SizedBox(width: 8),
                  if (vehicle.location != null) ...[
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        vehicle.location!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (vehicle.fuelCapacity != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.local_gas_station, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Capacidad: ${vehicle.fuelCapacity?.toInt()} L',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssetCard(AssetMock asset) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showAssetDetails(asset),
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
                      color: _getAssetTypeColor(asset.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getAssetTypeIcon(asset.type),
                      color: _getAssetTypeColor(asset.type),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Código: ${asset.code}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editAsset(asset);
                          break;
                        case 'delete':
                          _deleteAsset(asset);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Eliminar', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatusChip(asset.status),
                  const SizedBox(width: 8),
                  if (asset.location != null) ...[
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        asset.location!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (asset.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  asset.description!,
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
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddAssetDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Agregar Activo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Métodos para datos mock
  List<VehicleMock> _getMockVehicles() {
    return [
      VehicleMock(
        id: '1',
        name: 'Camioneta Toyota Hilux',
        brand: 'Toyota',
        model: 'Hilux',
        plate: 'ABC-123',
        status: 'available',
        location: 'Almacén Principal',
        type: 'pickup',
        fuelCapacity: 80.0,
      ),
      VehicleMock(
        id: '2',
        name: 'Van Ford Transit',
        brand: 'Ford',
        model: 'Transit',
        plate: 'XYZ-789',
        status: 'in_use',
        location: 'Campo A',
        type: 'van',
        fuelCapacity: 70.0,
      ),
      VehicleMock(
        id: '3',
        name: 'Excavadora Caterpillar',
        brand: 'Caterpillar',
        model: '320D',
        plate: 'DEF-456',
        status: 'maintenance',
        location: 'Taller',
        type: 'machinery',
        fuelCapacity: 400.0,
      ),
      VehicleMock(
        id: '4',
        name: 'Camión Volvo FH',
        brand: 'Volvo',
        model: 'FH 460',
        plate: 'GHI-321',
        status: 'available',
        location: 'Almacén B',
        type: 'truck',
        fuelCapacity: 600.0,
      ),
    ];
  }

  List<AssetMock> _getMockEquipment() {
    return [
      AssetMock(
        id: '1',
        name: 'Generador Diesel 50KW',
        code: 'GEN-001',
        type: 'generator',
        status: 'available',
        location: 'Almacén B',
        description: 'Generador eléctrico para emergencias',
      ),
      AssetMock(
        id: '2',
        name: 'Compresor de Aire',
        code: 'COM-001',
        type: 'compressor',
        status: 'in_use',
        location: 'Proyecto Este',
        description: 'Compresor para herramientas neumáticas',
      ),
      AssetMock(
        id: '3',
        name: 'Soldadora Eléctrica',
        code: 'SOL-001',
        type: 'welder',
        status: 'available',
        location: 'Taller',
        description: 'Soldadora industrial 220V',
      ),
      AssetMock(
        id: '4',
        name: 'Taladro Industrial',
        code: 'TAL-001',
        type: 'drill',
        status: 'maintenance',
        location: 'Taller',
        description: 'Taladro de columna para trabajos pesados',
      ),
    ];
  }

  List<AssetMock> _getMockOtherAssets() {
    return [
      AssetMock(
        id: '1',
        name: 'Contenedor 20ft',
        code: 'CON-001',
        type: 'container',
        status: 'available',
        location: 'Patio A',
        description: 'Contenedor para almacenamiento',
      ),
      AssetMock(
        id: '2',
        name: 'Oficina Móvil',
        code: 'OFF-001',
        type: 'office',
        status: 'in_use',
        location: 'Proyecto Oeste',
        description: 'Oficina temporal para supervisión',
      ),
      AssetMock(
        id: '3',
        name: 'Andamio Metálico',
        code: 'AND-001',
        type: 'scaffold',
        status: 'available',
        location: 'Almacén C',
        description: 'Andamio modular para construcción',
      ),
    ];
  }

  // Métodos de utilidad
  String _getStatusLabel(String status) {
    switch (status) {
      case 'available':
        return 'Disponible';
      case 'in_use':
        return 'En Uso';
      case 'maintenance':
        return 'Mantenimiento';
      case 'out_of_service':
        return 'Fuera de Servicio';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'in_use':
        return Colors.blue;
      case 'maintenance':
        return Colors.orange;
      case 'out_of_service':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getAssetTypeColor(String type) {
    switch (type) {
      case 'generator':
        return Colors.orange;
      case 'compressor':
        return Colors.blue;
      case 'welder':
        return Colors.red;
      case 'drill':
        return Colors.brown;
      case 'container':
        return Colors.purple;
      case 'office':
        return Colors.indigo;
      case 'scaffold':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getAssetTypeIcon(String type) {
    switch (type) {
      case 'generator':
        return Icons.power;
      case 'compressor':
        return Icons.air;
      case 'welder':
        return Icons.whatshot;
      case 'drill':
        return Icons.hardware;
      case 'container':
        return Icons.inventory_2;
      case 'office':
        return Icons.domain;
      case 'scaffold':
        return Icons.stairs;
      default:
        return Icons.build;
    }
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

  // Métodos de acción
  void _showAddAssetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.add_circle, color: Colors.green[600]),
            const SizedBox(width: 8),
            const Text('Agregar Nuevo Activo'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Formulario de creación de activos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text('🚗 Vehículos y Maquinaria'),
              Text('• Registrar vehículos de transporte'),
              Text('• Agregar maquinaria pesada'),
              Text('• Gestionar placas y documentos'),
              SizedBox(height: 12),
              Text('🔧 Equipos y Herramientas'),
              Text('• Registrar equipos industriales'),
              Text('• Inventario de herramientas'),
              Text('• Control de mantenimiento'),
              SizedBox(height: 12),
              Text('📦 Otros Activos'),
              Text('• Contenedores y estructuras'),
              Text('• Oficinas móviles'),
              Text('• Andamios y equipos auxiliares'),
              SizedBox(height: 16),
              Text(
                'Próximamente disponible',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.orange,
                ),
              ),
            ],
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
                SnackBar(
                  content: const Text('Funcionalidad en desarrollo'),
                  backgroundColor: Colors.orange[700],
                  action: SnackBarAction(
                    label: 'OK',
                    textColor: Colors.white,
                    onPressed: () {},
                  ),
                ),
              );
            },
            icon: const Icon(Icons.construction),
            label: const Text('Crear'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showVehicleDetails(VehicleMock vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.directions_car, color: Colors.blue[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${vehicle.brand} ${vehicle.model}'),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Placa:', vehicle.plate),
            _buildDetailRow('Estado:', _getStatusLabel(vehicle.status)),
            _buildDetailRow('Ubicación:', vehicle.location ?? 'Sin ubicación'),
            if (vehicle.type != null)
              _buildDetailRow('Tipo:', vehicle.type!),
            if (vehicle.fuelCapacity != null)
              _buildDetailRow('Capacidad combustible:', '${vehicle.fuelCapacity?.toInt()} L'),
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
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _editVehicle(vehicle);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  void _showAssetDetails(AssetMock asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_getAssetTypeIcon(asset.type), color: _getAssetTypeColor(asset.type)),
            const SizedBox(width: 8),
            Expanded(child: Text(asset.name)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Código:', asset.code),
            _buildDetailRow('Tipo:', asset.type),
            _buildDetailRow('Estado:', _getStatusLabel(asset.status)),
            _buildDetailRow('Ubicación:', asset.location ?? 'Sin ubicación'),
            if (asset.description != null) ...[
              const SizedBox(height: 8),
              const Text(
                'Descripción:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(asset.description!),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.green[600], size: 20),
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
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _editAsset(asset);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  void _editVehicle(VehicleMock vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Vehículo'),
        content: Text('Formulario de edición para ${vehicle.brand} ${vehicle.model}'),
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
                  content: Text('Edición de vehículos - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _editAsset(AssetMock asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Activo'),
        content: Text('Formulario de edición para ${asset.name}'),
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
                  content: Text('Edición de activos - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _deleteVehicle(VehicleMock vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Vehículo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber, size: 48, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text('¿Estás seguro de eliminar ${vehicle.brand} ${vehicle.model}?'),
            const SizedBox(height: 8),
            const Text(
              'Esta acción no se puede deshacer.',
              style: TextStyle(color: Colors.red),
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
                  content: Text('Eliminación de vehículos - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deleteAsset(AssetMock asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Activo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber, size: 48, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text('¿Estás seguro de eliminar ${asset.name}?'),
            const SizedBox(height: 8),
            const Text(
              'Esta acción no se puede deshacer.',
              style: TextStyle(color: Colors.red),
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
                  content: Text('Eliminación de activos - En desarrollo'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
