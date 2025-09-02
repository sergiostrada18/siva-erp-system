import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../features/logistics/presentation/bloc/logistics_asset_bloc.dart';
import '../../../features/logistics/presentation/bloc/logistics_asset_state.dart';
import '../../../features/logistics/presentation/bloc/logistics_asset_event.dart';
import '../../../features/logistics/domain/entities/logistics_enums.dart';
import '../../../features/logistics/presentation/pages/asset_detail_page.dart';

/// Pantalla de gestión de activos de logística
/// Implementa Clean Architecture y principios SOLID
class LogisticsAssetsScreen extends StatefulWidget {
  const LogisticsAssetsScreen({Key? key}) : super(key: key);

  @override
  State<LogisticsAssetsScreen> createState() => _LogisticsAssetsScreenState();
}

class _LogisticsAssetsScreenState extends State<LogisticsAssetsScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar datos de activos al inicializar la pantalla
    context.read<LogisticsAssetBloc>().add(LoadLogisticsAssets());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AppBar(
          title: const Text('Activos de Logística'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 4,
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _showSearch(context),
            ),
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilters(context),
            ),
          ],
        ),
      ),
      body: BlocBuilder<LogisticsAssetBloc, LogisticsAssetState>(
        builder: (context, state) {
          return _AssetsBody(
            state: state, 
            onAssetTap: (asset) => _navigateToAssetDetail(context, asset),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNewAsset(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Agregar nuevo activo',
      ),
    );
  }

  void _showSearch(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de búsqueda - En desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showFilters(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filtros - En desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _addNewAsset(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Nuevo Activo'),
        content: const Text('Formulario de creación de activos - En desarrollo'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToAssetDetail(BuildContext context, dynamic asset) async {
    // Navegar al detalle y esperar a que regrese
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<LogisticsAssetBloc>(),
          child: AssetDetailPage(assetId: asset.id),
        ),
      ),
    );
    // Cuando regresa, recargar la lista
    context.read<LogisticsAssetBloc>().add(LoadLogisticsAssets());
  }
}

class _AssetsBody extends StatelessWidget {
  final LogisticsAssetState state;
  final Function(dynamic) onAssetTap;
  
  const _AssetsBody({
    required this.state,
    required this.onAssetTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state is LogisticsAssetLoading) {
      return Column(
        children: [
          _buildStatsSection(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Cargando activos...'),
                ],
              ),
            ),
          ),
        ],
      );
    }
    
    if (state is LogisticsAssetError) {
      final errorMessage = (state as LogisticsAssetError).message;
      return Column(
        children: [
          _buildStatsSection(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Error al cargar activos',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<LogisticsAssetBloc>().add(LoadLogisticsAssets());
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    
    if (state is LogisticsAssetLoaded) {
      final assets = (state as LogisticsAssetLoaded).assets;
      
      if (assets.isEmpty) {
        return Column(
          children: [
            _buildStatsSection(),
            Expanded(
              child: Center(
                child: _buildEmptyState(),
              ),
            ),
          ],
        );
      }
      
      return Column(
        children: [
          _buildStatsSection(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lista de Activos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: assets.length,
                      itemBuilder: (context, index) {
                        final asset = assets[index];
                        return _buildAssetCard(asset, context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    
    // Estado por defecto
    return Column(
      children: [
        _buildStatsSection(),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Cargando...'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    // Calcular estadísticas solo si tenemos datos de lista cargados
    int totalAssets = 0;
    int activeAssets = 0;
    int maintenanceAssets = 0;
    int outOfServiceAssets = 0;
    
    if (state is LogisticsAssetLoaded) {
      final assets = (state as LogisticsAssetLoaded).assets;
      totalAssets = assets.length;
      
      for (final asset in assets) {
        switch (asset.status) {
          case LogisticsAssetStatus.active:
          case LogisticsAssetStatus.available:
          case LogisticsAssetStatus.inUse:
            activeAssets++;
            break;
          case LogisticsAssetStatus.maintenance:
          case LogisticsAssetStatus.repair:
            maintenanceAssets++;
            break;
          case LogisticsAssetStatus.outOfService:
            outOfServiceAssets++;
            break;
        }
      }
    }
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'Total',
              value: totalAssets.toString(),
              icon: Icons.inventory,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Activos',
              value: activeAssets.toString(),
              icon: Icons.check_circle,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Mant.',
              value: maintenanceAssets.toString(),
              icon: Icons.build,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'F. Serv.',
              value: outOfServiceAssets.toString(),
              icon: Icons.error,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.inventory_2_outlined,
          size: 80,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 16),
        Text(
          'No hay activos registrados',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Comienza agregando tu primer activo de logística',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Los activos pueden ser vehículos, equipos, embarcaciones, etc.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildAssetCard(asset, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => onAssetTap(asset),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: _getStatusColor(asset.status),
                radius: 20,
                child: Icon(
                  _getAssetIcon(asset.type),
                  color: Colors.white,
                  size: 20,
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
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      asset.assetCode,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getStatusColor(asset.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        asset.status.displayName,
                        style: TextStyle(
                          color: _getStatusColor(asset.status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(status) {
    switch (status) {
      case LogisticsAssetStatus.active:
      case LogisticsAssetStatus.available:
      case LogisticsAssetStatus.inUse:
        return Colors.green;
      case LogisticsAssetStatus.maintenance:
      case LogisticsAssetStatus.repair:
        return Colors.orange;
      case LogisticsAssetStatus.outOfService:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getAssetIcon(type) {
    switch (type) {
      case LogisticsAssetType.vehicle:
        return Icons.directions_car;
      case LogisticsAssetType.boat:
        return Icons.directions_boat;
      case LogisticsAssetType.airConditioning:
        return Icons.ac_unit;
      case LogisticsAssetType.weldingMachine:
        return Icons.build;
      case LogisticsAssetType.specializedEquipment:
        return Icons.precision_manufacturing;
      default:
        return Icons.category;
    }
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