// 🏠 IT Management Module - IT Assets List Page
// Página principal para mostrar lista de activos IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/it_asset_cubit.dart';
import '../bloc/it_asset_state.dart';
import '../../domain/entities/it_asset.dart';
import '../widgets/it_asset_card.dart';
import '../widgets/it_asset_search_bar.dart';
import '../widgets/it_asset_filter_drawer.dart';
import '../widgets/it_asset_statistics_card.dart';
import '../widgets/it_asset_floating_actions.dart';
import '../widgets/notification_widgets.dart';
import 'it_asset_details_page.dart';
import 'it_asset_form_page.dart';
import '../../services/service_locator.dart';

class ITAssetsListPage extends StatelessWidget {
  const ITAssetsListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ITServiceLocator.itAssetCubit..loadAssets(),
      child: const ITAssetsListView(),
    );
  }
}

class ITAssetsListView extends StatefulWidget {
  const ITAssetsListView({Key? key}) : super(key: key);

  @override
  State<ITAssetsListView> createState() => _ITAssetsListViewState();
}

class _ITAssetsListViewState extends State<ITAssetsListView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(context),
      endDrawer: const ITAssetFilterDrawer(),
      floatingActionButton: const ITAssetFloatingActions(),
      body: BlocConsumer<ITAssetCubit, ITAssetState>(
        listener: (context, state) {
          if (state is ITAssetError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                action: state.canRetry
                    ? SnackBarAction(
                        label: 'Reintentar',
                        textColor: Colors.white,
                        onPressed: () => context.read<ITAssetCubit>().loadAssets(refresh: true),
                      )
                    : null,
              ),
            );
          } else if (state is ITAssetOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<ITAssetCubit>().loadAssets(refresh: true),
            child: Column(
              children: [
                // Barra de búsqueda
                const ITAssetSearchBar(),
                
                // Estadísticas (si están disponibles)
                if (state is ITAssetLoaded && state.statistics.isNotEmpty)
                  ITAssetStatisticsCard(statistics: state.statistics),
                
                // Lista de activos
                Expanded(
                  child: _buildAssetsList(context, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text(
        '💻 Activos IT',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      elevation: 2,
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      actions: [
        // Botón de notificaciones
        ITNotificationBadge(
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notificaciones IT',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) => SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: const ITNotificationsList(),
                ),
              );
            },
          ),
        ),
        
        // Botón de ordenamiento
        BlocBuilder<ITAssetCubit, ITAssetState>(
          builder: (context, state) {
            return PopupMenuButton<ITAssetSortOption>(
              icon: const Icon(Icons.sort),
              tooltip: 'Ordenar por',
              onSelected: (option) {
                context.read<ITAssetCubit>().setSortOption(option);
              },
              itemBuilder: (context) => ITAssetSortOption.values.map((option) {
                final isSelected = state is ITAssetLoaded && state.sortOption == option;
                final isAscending = state is ITAssetLoaded && state.isAscending;
                
                return PopupMenuItem(
                  value: option,
                  child: Row(
                    children: [
                      Text(option.icon),
                      const SizedBox(width: 8),
                      Expanded(child: Text(option.displayName)),
                      if (isSelected)
                        Icon(
                          isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        
        // Botón de filtros
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: 'Filtros',
          onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        
        // Botón de sincronización
        BlocBuilder<ITAssetCubit, ITAssetState>(
          builder: (context, state) {
            final isLoading = state is ITAssetLoading || state is ITAssetSyncing;
            
            return IconButton(
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              tooltip: 'Sincronizar',
              onPressed: isLoading
                  ? null
                  : () => context.read<ITAssetCubit>().loadAssets(refresh: true),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAssetsList(BuildContext context, ITAssetState state) {
    if (state is ITAssetInitial || (state is ITAssetLoading && !state.isRefreshing)) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando activos...'),
          ],
        ),
      );
    }

    if (state is ITAssetError) {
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
              'Error al cargar activos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.read<ITAssetCubit>().loadAssets(refresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (state is ITAssetLoaded) {
      if (state.filteredAssets.isEmpty) {
        return _buildEmptyState(context, state);
      }

      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: state.filteredAssets.length,
        itemBuilder: (context, index) {
          final asset = state.filteredAssets[index];
          
          return ITAssetCard(
            asset: asset,
            onTap: () => _navigateToDetails(context, asset.id),
            onEdit: () => _navigateToEdit(context, asset),
            onAssign: () => _showAssignDialog(context, asset),
            onUnassign: () => _showUnassignDialog(context, asset),
            onDelete: () => _showDeleteDialog(context, asset),
          );
        },
      );
    }

    if (state is ITAssetSyncing) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(value: state.progress),
            const SizedBox(height: 16),
            Text(state.currentOperation),
            const SizedBox(height: 8),
            Text('${state.syncedItems}/${state.totalItems} elementos'),
          ],
        ),
      );
    }

    return const Center(child: Text('Estado desconocido'));
  }

  Widget _buildEmptyState(BuildContext context, ITAssetLoaded state) {
    final hasFilters = state.filters.isNotEmpty || state.searchQuery.isNotEmpty;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.computer_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No se encontraron activos' : 'No hay activos registrados',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Intenta cambiar los filtros o términos de búsqueda'
                : 'Agrega tu primer activo IT para comenzar',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (hasFilters)
            TextButton.icon(
              onPressed: () => context.read<ITAssetCubit>().clearFilters(),
              icon: const Icon(Icons.clear),
              label: const Text('Limpiar filtros'),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _navigateToCreate(context),
              icon: const Icon(Icons.add),
              label: const Text('Agregar activo'),
            ),
        ],
      ),
    );
  }

  void _navigateToDetails(BuildContext context, String assetId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ITAssetDetailsPage(assetId: assetId),
      ),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ITAssetFormPage(),
      ),
    );
  }

  void _navigateToEdit(BuildContext context, ITAsset asset) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ITAssetFormPage(asset: asset),
      ),
    );
  }

  void _showAssignDialog(BuildContext context, ITAsset asset) {
    // TODO: Implementar diálogo de asignación
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Asignar Activo'),
        content: const Text('Funcionalidad de asignación en desarrollo...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showUnassignDialog(BuildContext context, ITAsset asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desasignar Activo'),
        content: Text('¿Estás seguro de desasignar "${asset.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ITAssetCubit>().unassignAsset(asset.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Desasignar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ITAsset asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Activo'),
        content: Text('¿Estás seguro de eliminar "${asset.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ITAssetCubit>().deleteAsset(asset.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
