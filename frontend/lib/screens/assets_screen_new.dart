import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/asset_provider.dart';
import '../models/asset.dart';
import 'asset_form_screen.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'all';
  String _typeFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssetProvider>(context, listen: false).fetchAssets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildHeader(),
          _buildStatsCards(),
          _buildFilters(),
          Expanded(
            child: Consumer<AssetProvider>(
              builder: (context, assetProvider, child) {
                if (assetProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (assetProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${assetProvider.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => assetProvider.fetchAssets(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredAssets = _filterAssets(assetProvider.assets);

                if (filteredAssets.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredAssets.length,
                  itemBuilder: (context, index) {
                    final asset = filteredAssets[index];
                    return _buildAssetCard(asset);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.devices,
              color: Color(0xFF3B82F6),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gestión de Activos',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Administra y controla todos los activos de la empresa',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AssetFormScreen(),
                ),
              ).then((_) {
                // Recargar activos después de crear uno nuevo
                Provider.of<AssetProvider>(context, listen: false).fetchAssets();
              });
            },
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Nuevo Activo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Consumer<AssetProvider>(
      builder: (context, provider, child) {
        final assets = provider.assets;
        final totalAssets = assets.length;
        final activeAssets = assets.where((a) => a.status == 'disponible').length;
        final inUseAssets = assets.where((a) => a.status == 'en_uso').length;
        final maintenanceAssets = assets.where((a) => a.status == 'mantenimiento').length;

        return Container(
          padding: const EdgeInsets.all(24),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Activos',
                  value: totalAssets.toString(),
                  icon: Icons.devices,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Disponibles',
                  value: activeAssets.toString(),
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'En Uso',
                  value: inUseAssets.toString(),
                  icon: Icons.assignment_ind,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Mantenimiento',
                  value: maintenanceAssets.toString(),
                  icon: Icons.build_outlined,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Buscar activos',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'disponible', child: Text('Disponible')),
                    DropdownMenuItem(value: 'en_uso', child: Text('En uso')),
                    DropdownMenuItem(value: 'mantenimiento', child: Text('Mantenimiento')),
                    DropdownMenuItem(value: 'reparacion', child: Text('Reparación')),
                    DropdownMenuItem(value: 'retirado', child: Text('Retirado')),
                  ],
                  onChanged: (value) => setState(() => _statusFilter = value!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _typeFilter,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'equipo', child: Text('Equipo')),
                    DropdownMenuItem(value: 'herramienta', child: Text('Herramienta')),
                    DropdownMenuItem(value: 'vehiculo', child: Text('Vehículo')),
                    DropdownMenuItem(value: 'mobiliario', child: Text('Mobiliario')),
                    DropdownMenuItem(value: 'electronico', child: Text('Electrónico')),
                  ],
                  onChanged: (value) => setState(() => _typeFilter = value!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Asset> _filterAssets(List<Asset> assets) {
    return assets.where((asset) {
      final matchesSearch = _searchController.text.isEmpty ||
          asset.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          asset.assetCode.toLowerCase().contains(_searchController.text.toLowerCase());

      final matchesStatus = _statusFilter == 'all' || asset.status == _statusFilter;
      final matchesType = _typeFilter == 'all' || asset.assetType == _typeFilter;

      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }

  Widget _buildAssetCard(Asset asset) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Navegar a la pantalla de detalles con pestañas
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AssetDetailTabbedScreen(asset: asset),
            ),
          ).then((_) {
            // Recargar activos al regresar
            Provider.of<AssetProvider>(context, listen: false).fetchAssets();
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono de estado
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getStatusColor(asset.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getAssetIcon(asset.assetType),
                  color: _getStatusColor(asset.status),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Información principal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Código: ${asset.assetCode}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(asset.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getStatusLabel(asset.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getAssetTypeLabel(asset.assetType),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Botón de acciones
              PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: ListTile(
                      leading: Icon(Icons.visibility),
                      title: Text('Ver detalles'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Editar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 'view':
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AssetDetailTabbedScreen(asset: asset),
                        ),
                      );
                      break;
                    case 'edit':
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AssetFormScreen(asset: asset),
                        ),
                      ).then((_) {
                        Provider.of<AssetProvider>(context, listen: false).fetchAssets();
                      });
                      break;
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.devices_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay activos',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega activos para comenzar',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AssetFormScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Crear Primer Activo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'disponible':
        return Colors.green;
      case 'en_uso':
        return Colors.blue;
      case 'mantenimiento':
        return Colors.orange;
      case 'reparacion':
        return Colors.red;
      case 'retirado':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'disponible':
        return 'Disponible';
      case 'en_uso':
        return 'En Uso';
      case 'mantenimiento':
        return 'Mantenimiento';
      case 'reparacion':
        return 'Reparación';
      case 'retirado':
        return 'Retirado';
      default:
        return 'Desconocido';
    }
  }

  IconData _getAssetIcon(String type) {
    switch (type) {
      case 'equipo':
        return Icons.precision_manufacturing;
      case 'herramienta':
        return Icons.build;
      case 'vehiculo':
        return Icons.directions_car;
      case 'mobiliario':
        return Icons.chair;
      case 'electronico':
        return Icons.computer;
      default:
        return Icons.inventory;
    }
  }

  String _getAssetTypeLabel(String type) {
    switch (type) {
      case 'equipo':
        return 'Equipo';
      case 'herramienta':
        return 'Herramienta';
      case 'vehiculo':
        return 'Vehículo';
      case 'mobiliario':
        return 'Mobiliario';
      case 'electronico':
        return 'Electrónico';
      default:
        return type;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Pantalla con pestañas para detalles del activo
class AssetDetailTabbedScreen extends StatefulWidget {
  final Asset asset;

  const AssetDetailTabbedScreen({
    super.key,
    required this.asset,
  });

  @override
  State<AssetDetailTabbedScreen> createState() => _AssetDetailTabbedScreenState();
}

class _AssetDetailTabbedScreenState extends State<AssetDetailTabbedScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AssetFormScreen(asset: widget.asset),
                ),
              );
            },
            tooltip: 'Editar Activo',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.info), text: 'Información'),
            Tab(icon: Icon(Icons.history), text: 'Historial'),
            Tab(icon: Icon(Icons.folder), text: 'Documentos'),
            Tab(icon: Icon(Icons.photo), text: 'Fotos'),
            Tab(icon: Icon(Icons.build), text: 'Mantenimiento'),
            Tab(icon: Icon(Icons.assignment), text: 'Asignaciones'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AssetInfoTab(asset: widget.asset),
          _AssetHistoryTab(asset: widget.asset),
          _AssetDocumentsTab(asset: widget.asset),
          _AssetPhotosTab(asset: widget.asset),
          _AssetMaintenanceTab(asset: widget.asset),
          _AssetAssignmentsTab(asset: widget.asset),
        ],
      ),
    );
  }
}

// Pestañas individuales
class _AssetInfoTab extends StatelessWidget {
  final Asset asset;

  const _AssetInfoTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard('Información General', [
            _buildInfoRow('Nombre', asset.name),
            _buildInfoRow('Código', asset.assetCode),
            _buildInfoRow('Tipo', asset.assetType),
            _buildInfoRow('Estado', asset.status),
            _buildInfoRow('Descripción', asset.description ?? 'No especificada'),
            _buildInfoRow('Ubicación', asset.location ?? 'No especificada'),
          ]),
          const SizedBox(height: 16),
          _buildInfoCard('Información Técnica', [
            _buildInfoRow('Marca', asset.brand ?? 'No especificada'),
            _buildInfoRow('Modelo', asset.model ?? 'No especificado'),
            _buildInfoRow('Número de Serie', asset.serialNumber ?? 'No especificado'),
          ]),
          const SizedBox(height: 16),
          _buildInfoCard('Información de Compra', [
            _buildInfoRow('Proveedor', asset.supplier ?? 'No especificado'),
            _buildInfoRow('Precio de Compra', asset.purchasePrice != null 
                ? '\$${asset.purchasePrice!.toStringAsFixed(2)}' 
                : 'No especificado'),
            _buildInfoRow('Fecha de Compra', asset.purchaseDate?.toString() ?? 'No especificada'),
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}

class _AssetHistoryTab extends StatelessWidget {
  final Asset asset;

  const _AssetHistoryTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Historial del activo - En desarrollo'),
    );
  }
}

class _AssetDocumentsTab extends StatelessWidget {
  final Asset asset;

  const _AssetDocumentsTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Documentos del activo - En desarrollo'),
    );
  }
}

class _AssetPhotosTab extends StatelessWidget {
  final Asset asset;

  const _AssetPhotosTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Fotos del activo - En desarrollo'),
    );
  }
}

class _AssetMaintenanceTab extends StatelessWidget {
  final Asset asset;

  const _AssetMaintenanceTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Mantenimiento del activo - En desarrollo'),
    );
  }
}

class _AssetAssignmentsTab extends StatelessWidget {
  final Asset asset;

  const _AssetAssignmentsTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Asignaciones del activo - En desarrollo'),
    );
  }
}
