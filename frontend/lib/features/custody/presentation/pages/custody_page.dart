/// Página principal del módulo de resguardos
/// Implementa Clean Architecture con BLoC pattern
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/custody.dart';
import '../bloc/custody_bloc.dart';
import '../bloc/custody_event.dart';
import '../bloc/custody_state.dart';
import '../widgets/custody_card.dart';
import '../widgets/create_custody_dialog_debug.dart';
import '../widgets/custody_detail_dialog.dart';

class CustodyPage extends StatefulWidget {
  const CustodyPage({super.key});

  @override
  State<CustodyPage> createState() => _CustodyPageState();
}

class _CustodyPageState extends State<CustodyPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Cargar datos iniciales
    context.read<CustodyBloc>().add(const LoadCustodies());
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
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          _buildFilters(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllCustodiesTab(),
                _buildActiveCustodiesTab(),
                _buildOverdueCustodiesTab(),
                _buildReturnedCustodiesTab(),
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
            blurRadius: 10,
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
                  'Administración de Resguardos',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gestiona la asignación y devolución de activos',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          _buildHeaderStats(),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _showCreateCustodyDialog,
            icon: const Icon(Icons.add),
            label: const Text('Nuevo Resguardo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStats() {
    return BlocBuilder<CustodyBloc, CustodyState>(
      builder: (context, state) {
        if (state is CustodyLoaded) {
          final total = state.custodies.length;
          final active = state.custodies.where((c) => c.status == CustodyStatus.active).length;
          final overdue = state.custodies.where((c) => c.isOverdue).length;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatItem('Total', total.toString(), Colors.blue),
                const SizedBox(width: 16),
                _buildStatItem('Activos', active.toString(), Colors.green),
                const SizedBox(width: 16),
                _buildStatItem('Vencidos', overdue.toString(), Colors.red),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Theme.of(context).primaryColor,
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: Theme.of(context).primaryColor,
        tabs: const [
          Tab(text: 'Todos', icon: Icon(Icons.list)),
          Tab(text: 'Activos', icon: Icon(Icons.assignment_turned_in)),
          Tab(text: 'Vencidos', icon: Icon(Icons.warning)),
          Tab(text: 'Devueltos', icon: Icon(Icons.assignment_return)),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por empleado, activo o ID...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (query) {
                context.read<CustodyBloc>().add(SearchCustodies(query));
              },
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () {
              context.read<CustodyBloc>().add(const LoadCustodies(forceRefresh: true));
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
    );
  }

  Widget _buildAllCustodiesTab() {
    return BlocConsumer<CustodyBloc, CustodyState>(
      listener: (context, state) {
        if (state is CustodyError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is CustodyOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is CustodyLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is CustodyError) {
          return _buildErrorState(state);
        }

        if (state is CustodyLoaded) {
          return _buildCustodyList(state.filteredCustodies);
        }

        return _buildEmptyState();
      },
    );
  }

  Widget _buildActiveCustodiesTab() {
    return BlocBuilder<CustodyBloc, CustodyState>(
      builder: (context, state) {
        if (state is CustodyLoaded) {
          final activeCustodies = state.filteredCustodies
              .where((custody) => custody.status == CustodyStatus.active)
              .toList();
          return _buildCustodyList(activeCustodies);
        }
        return _buildEmptyState();
      },
    );
  }

  Widget _buildReturnedCustodiesTab() {
    return BlocBuilder<CustodyBloc, CustodyState>(
      builder: (context, state) {
        if (state is CustodyLoaded) {
          final returnedCustodies = state.filteredCustodies
              .where((custody) => custody.status == CustodyStatus.returned)
              .toList();
          return _buildCustodyList(returnedCustodies);
        }
        return _buildEmptyState();
      },
    );
  }

  Widget _buildOverdueCustodiesTab() {
    return BlocBuilder<CustodyBloc, CustodyState>(
      builder: (context, state) {
        if (state is CustodyLoaded) {
          final overdueCustodies = state.filteredCustodies
              .where((custody) => custody.isOverdue)
              .toList();
          return _buildCustodyList(overdueCustodies);
        }
        return _buildEmptyState();
      },
    );
  }

  Widget _buildCustodyList(List<Custody> custodies) {
    if (custodies.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<CustodyBloc>().add(const LoadCustodies(forceRefresh: true));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: custodies.length,
        itemBuilder: (context, index) {
          final custody = custodies[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CustodyCard(
              custody: custody,
              onTap: () => _showCustodyDetail(custody),
              onReturn: () => _showReturnDialog(custody),
              onPartialReturn: () => _showPartialReturnDialog(custody),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_ind_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay resguardos disponibles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea un nuevo resguardo para comenzar',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(CustodyError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            state.message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.red,
            ),
          ),
          if (state.details != null) ...[
            const SizedBox(height: 8),
            Text(
              state.details!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.read<CustodyBloc>().add(const LoadCustodies(forceRefresh: true));
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateCustodyDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateCustodyDialog(
        onSubmit: (request) {
          context.read<CustodyBloc>().add(CreateCustody(request));
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showCustodyDetail(Custody custody) {
    showDialog(
      context: context,
      builder: (context) => CustodyDetailDialog(custody: custody),
    );
  }

  void _showReturnDialog(Custody custody) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Devolver Resguardo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Confirmas la devolución completa del resguardo ${custody.custodyId}?'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Condición de devolución',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Store condition
              },
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Notas adicionales',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) {
                // Store notes
              },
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
              context.read<CustodyBloc>().add(ReturnCustody(
                custodyId: custody.custodyId,
                returnCondition: 'Buena', // Get from form
                returnNotes: '', // Get from form
              ));
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar Devolución'),
          ),
        ],
      ),
    );
  }

  void _showPartialReturnDialog(Custody custody) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Devolución Parcial'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Selecciona los activos a devolver del resguardo ${custody.custodyId}:'),
            const SizedBox(height: 16),
            ...custody.activeAssets.map((asset) => CheckboxListTile(
              title: Text(asset.assetName),
              subtitle: Text(asset.assetCode),
              value: false, // Manage state
              onChanged: (bool? value) {
                // Handle selection
              },
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              // Get selected assets
              final selectedAssets = <String>[]; // From form
              context.read<CustodyBloc>().add(PartialReturnCustody(
                custodyId: custody.custodyId,
                returnedAssetIds: selectedAssets,
                notes: '',
              ));
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Devolver Seleccionados'),
          ),
        ],
      ),
    );
  }
}
