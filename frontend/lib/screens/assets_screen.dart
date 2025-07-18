import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/asset_provider.dart';
import '../models/asset.dart';
import '../widgets/common_widgets.dart' as widgets;
import 'asset_form_screen.dart';
import 'asset_view_screen.dart';
import 'asset_detail_screen.dart';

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
          _buildModernHeader(),
          _buildStatsCards(),
          _buildFilters(),
          Expanded(
            child: Consumer<AssetProvider>(
              builder: (context, assetProvider, child) {
                if (assetProvider.isLoading) {
                  return const widgets.LoadingWidget();
                }

                if (assetProvider.error != null) {
                  return widgets.ErrorWidget(
                    message: assetProvider.error!,
                    onRetry: () => assetProvider.fetchAssets(),
                  );
                }

                final filteredAssets = _filterAssets(assetProvider.assets);

                if (filteredAssets.isEmpty) {
                  return const widgets.EmptyStateWidget(
                    icon: Icons.inventory_2_outlined,
                    title: 'No se encontraron activos',
                    subtitle: 'No hay activos que coincidan con los filtros seleccionados',
                  );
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

  Widget _buildModernHeader() {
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
              );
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
        final activeAssets = assets.where((a) => a.status == 'Activo').length;
        final maintenanceAssets = assets.where((a) => a.status == 'En Mantenimiento').length;
        final retiredAssets = assets.where((a) => a.status == 'Dado de Baja').length;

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
                  title: 'Activos',
                  value: activeAssets.toString(),
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFF10B981),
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
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Dados de Baja',
                  value: retiredAssets.toString(),
                  icon: Icons.disabled_by_default_outlined,
                  color: const Color(0xFFEF4444),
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
                    DropdownMenuItem(value: 'equipo_computo', child: Text('Equipo de Cómputo')),
                    DropdownMenuItem(value: 'vehiculo', child: Text('Vehículo')),
                    DropdownMenuItem(value: 'mobiliario', child: Text('Mobiliario')),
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
          print('Navegando a asset con ID: ${asset.id}');
          print('Asset completo: ${asset.toString()}');
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AssetViewScreen(assetId: asset.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con nombre y acciones
              Row(
                children: [
                  // Icono de estado
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getStatusColor(asset.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getAssetIcon(asset.assetType),
                      color: _getStatusColor(asset.status),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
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
                              'Código: ${asset.assetCode}',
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
                  // Menú de acciones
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
                      const PopupMenuItem(
                        value: 'custody',
                        child: ListTile(
                          leading: Icon(Icons.assignment_ind),
                          title: Text('Asignar resguardo'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'view':
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AssetViewScreen(assetId: asset.id),
                            ),
                          );
                          break;
                        case 'edit':
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AssetDetailScreen(assetId: asset.id),
                            ),
                          );
                          break;
                        case 'custody':
                          // TODO: Implementar navegación a asignación de resguardo
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Funcionalidad de resguardo pendiente'),
                            ),
                          );
                          break;
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Información detallada
              Row(
                children: [
                  Expanded(
                    child: _buildInfoChip(
                      'Tipo',
                      _getAssetTypeLabel(asset.assetType),
                      Icons.category,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (asset.location?.isNotEmpty == true)
                    Expanded(
                      child: _buildInfoChip(
                        'Ubicación',
                        asset.location!,
                        Icons.location_on,
                      ),
                    ),
                ],
              ),
              // Hipervínculos contextuales
              if (asset.assignedTo != null || asset.supplier != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Text(
                  'Enlaces relacionados',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (asset.assignedTo != null)
                      _buildContextualLink(
                        'Ver empleado asignado',
                        Icons.person,
                        () {
                          // TODO: Navegar a detalle del empleado
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Navegando a empleado ${asset.assignedTo}'),
                            ),
                          );
                        },
                      ),
                    if (asset.supplier != null)
                      _buildContextualLink(
                        'Ver proveedor',
                        Icons.business,
                        () {
                          // TODO: Navegar a detalle del proveedor
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Navegando a proveedor ${asset.supplier}'),
                            ),
                          );
                        },
                      ),
                    _buildContextualLink(
                      'Historial',
                      Icons.history,
                      () {
                        // TODO: Navegar a historial de mantenimiento
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Navegando a historial de mantenimiento'),
                          ),
                        );
                      },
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

  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$label: $value',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
              overflow: TextOverflow.ellipsis,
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
      default:
        return Colors.grey;
    }
  }

  IconData _getAssetIcon(String type) {
    switch (type) {
      case 'equipo':
        return Icons.precision_manufacturing;
      case 'herramienta':
        return Icons.build;
      case 'equipo_computo':
        return Icons.computer;
      case 'vehiculo':
        return Icons.directions_car;
      case 'mobiliario':
        return Icons.chair;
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
      case 'equipo_computo':
        return 'Equipo de Cómputo';
      case 'vehiculo':
        return 'Vehículo';
      case 'mobiliario':
        return 'Mobiliario';
      default:
        return type;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'disponible':
        return 'Disponible';
      case 'en_uso':
        return 'En uso';
      case 'mantenimiento':
        return 'Mantenimiento';
      default:
        return status;
    }
  }

  Widget _buildContextualLink(String text, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.blue[600]),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
