// 🎫 IT Management Module - IT Tickets Page
// Página principal para gestión de tickets IT con Clean Architecture

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/it_ticket.dart';
import '../../services/service_locator.dart';
import '../../services/analytics_service.dart';
import '../bloc/it_ticket_cubit.dart';
import '../bloc/it_ticket_state.dart';
import '../widgets/it_ticket_card.dart';
import '../widgets/it_ticket_filter_dialog.dart';
import '../widgets/it_ticket_form_dialog.dart';
import '../widgets/it_ticket_stats_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart' as custom_widgets;
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/permission_helper.dart';

class ITTicketsPage extends StatefulWidget {
  const ITTicketsPage({super.key});

  @override
  State<ITTicketsPage> createState() => _ITTicketsPageState();
}

class _ITTicketsPageState extends State<ITTicketsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  Map<String, dynamic> _activeFilters = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    
    // Rastrear acceso al módulo
    ITServiceLocator.analyticsService.trackEvent(
      ITAnalyticsEvent.moduleAccessed,
      properties: {'module': 'it_tickets'},
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ITServiceLocator.itTicketCubit..loadAllTickets(),
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Column(
          children: [
            _buildStatsSection(),
            _buildTabBar(),
            _buildSearchAndFilters(),
            Expanded(child: _buildTabBarView()),
          ],
        ),
        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }

  /// App Bar con título y acciones
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Row(
        children: [
          Icon(Icons.support_agent, size: 28),
          SizedBox(width: 12),
          Text(
            'Tickets IT',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        // Botón de notificaciones
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => _showNotifications(),
          tooltip: 'Notificaciones',
        ),
        // Botón de exportar (solo con permisos)
        if (PermissionHelper.canExport())
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () => _exportTickets(),
            tooltip: 'Exportar Tickets',
          ),
        // Menú de opciones
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'refresh',
              child: ListTile(
                leading: Icon(Icons.refresh),
                title: Text('Actualizar'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            if (PermissionHelper.canView())
              const PopupMenuItem(
                value: 'stats',
                child: ListTile(
                  leading: Icon(Icons.analytics_outlined),
                  title: Text('Estadísticas'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            const PopupMenuItem(
              value: 'settings',
              child: ListTile(
                leading: Icon(Icons.settings_outlined),
                title: Text('Configuración'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de estadísticas
  Widget _buildStatsSection() {
    return BlocBuilder<ITTicketCubit, ITTicketState>(
      builder: (context, state) {
        if (state is ITTicketLoaded) {
          return ITTicketStatsWidget(tickets: state.tickets);
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// Tab Bar para filtrar por estado
  Widget _buildTabBar() {
    return Container(
      color: Colors.grey[100],
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: AppColors.primary,
        labelColor: AppColors.primary,
        unselectedLabelColor: Colors.grey[600],
        onTap: _onTabChanged,
        tabs: const [
          Tab(
            icon: Icon(Icons.all_inbox),
            text: 'Todos',
          ),
          Tab(
            icon: Icon(Icons.new_releases),
            text: 'Abiertos',
          ),
          Tab(
            icon: Icon(Icons.work),
            text: 'En Progreso',
          ),
          Tab(
            icon: Icon(Icons.check_circle),
            text: 'Resueltos',
          ),
          Tab(
            icon: Icon(Icons.archive),
            text: 'Cerrados',
          ),
        ],
      ),
    );
  }

  /// Barra de búsqueda y filtros
  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Campo de búsqueda
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar tickets...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              onChanged: _performSearch,
            ),
          ),
          const SizedBox(width: 12),
          // Botón de filtros
          Container(
            decoration: BoxDecoration(
              color: _activeFilters.isNotEmpty 
                  ? AppColors.primary 
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(
                Icons.filter_list,
                color: _activeFilters.isNotEmpty 
                    ? Colors.white 
                    : Colors.grey[600],
              ),
              onPressed: _showFilterDialog,
              tooltip: 'Filtros',
            ),
          ),
        ],
      ),
    );
  }

  /// Vista principal con tabs
  Widget _buildTabBarView() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildTicketsList(), // Todos
        _buildTicketsList(status: TicketStatus.open), // Abiertos
        _buildTicketsList(status: TicketStatus.inProgress), // En Progreso
        _buildTicketsList(status: TicketStatus.resolved), // Resueltos
        _buildTicketsList(status: TicketStatus.closed), // Cerrados
      ],
    );
  }

  /// Lista de tickets
  Widget _buildTicketsList({TicketStatus? status}) {
    return BlocBuilder<ITTicketCubit, ITTicketState>(
      builder: (context, state) {
        if (state is ITTicketLoading) {
          return const LoadingWidget();
        }

        if (state is ITTicketError) {
          return custom_widgets.CustomErrorWidget(
            message: state.message,
            onRetry: () => _loadTickets(status),
          );
        }

        if (state is ITTicketLoaded) {
          final tickets = status != null
              ? state.tickets.where((t) => t.status == status).toList()
              : state.tickets;

          if (tickets.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.assignment_outlined,
              title: status != null 
                  ? 'No hay tickets ${_getStatusText(status)}'
                  : 'No hay tickets',
              subtitle: 'Los tickets aparecerán aquí cuando se creen.',
              actionButton: PermissionHelper.canCreate()
                  ? ElevatedButton.icon(
                      onPressed: _createNewTicket,
                      icon: const Icon(Icons.add),
                      label: const Text('Crear Ticket'),
                    )
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refreshTickets(status),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ITTicketCard(
                    ticket: ticket,
                    onTap: () => _viewTicketDetails(ticket),
                    onStatusChanged: PermissionHelper.canEdit()
                        ? (newStatus) => _updateTicketStatus(ticket, newStatus)
                        : null,
                    onDelete: PermissionHelper.canDelete()
                        ? () => _deleteTicket(ticket)
                        : null,
                  ),
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Floating Action Button
  Widget? _buildFloatingActionButton() {
    if (!PermissionHelper.canCreate()) return null;

    return FloatingActionButton.extended(
      onPressed: _createNewTicket,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Nuevo Ticket'),
    );
  }

  // 📱 Event Handlers

  void _onTabChanged(int index) {
    TicketStatus? status;
    switch (index) {
      case 1:
        status = TicketStatus.open;
        break;
      case 2:
        status = TicketStatus.inProgress;
        break;
      case 3:
        status = TicketStatus.resolved;
        break;
      case 4:
        status = TicketStatus.closed;
        break;
    }
    _loadTickets(status);
  }

  void _performSearch(String query) {
    context.read<ITTicketCubit>().searchTickets(query);
    
    // Analytics
    if (query.isNotEmpty) {
      ITServiceLocator.analyticsService.trackEvent(
        ITAnalyticsEvent.searchPerformed,
        properties: {'query_length': query.length},
      );
    }
  }

  void _showFilterDialog() async {
    final filters = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => ITTicketFilterDialog(
        currentFilters: _activeFilters,
      ),
    );

    if (filters != null) {
      setState(() {
        _activeFilters = filters;
      });
      context.read<ITTicketCubit>().applyFilters(filters);
      
      // Analytics
      ITServiceLocator.analyticsService.trackEvent(
        ITAnalyticsEvent.filterApplied,
        properties: {'filter_count': filters.length},
      );
    }
  }

  void _createNewTicket() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const ITTicketFormDialog(),
    );

    if (result == true) {
      _refreshTickets(null);
    }
  }

  void _viewTicketDetails(ITTicket ticket) {
    // Analytics
    ITServiceLocator.analyticsService.trackEvent(
      ITAnalyticsEvent.assetViewed,
      properties: {'ticket_id': ticket.id},
    );

    Navigator.of(context).pushNamed(
      '/it-management/tickets/details',
      arguments: ticket,
    );
  }

  void _updateTicketStatus(ITTicket ticket, TicketStatus newStatus) {
    final updatedTicket = ticket.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    
    context.read<ITTicketCubit>().updateTicket(ticket.id, updatedTicket);
  }

  void _deleteTicket(ITTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text(
          '¿Estás seguro de que deseas eliminar el ticket "${ticket.title}"?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      context.read<ITTicketCubit>().deleteTicket(ticket.id);
    }
  }

  void _loadTickets(TicketStatus? status) {
    if (status != null) {
      context.read<ITTicketCubit>().loadTicketsByStatus(status);
    } else {
      context.read<ITTicketCubit>().loadAllTickets();
    }
  }

  Future<void> _refreshTickets(TicketStatus? status) async {
    _loadTickets(status);
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh':
        _refreshTickets(null);
        break;
      case 'stats':
        Navigator.of(context).pushNamed('/it-management/tickets/stats');
        break;
      case 'settings':
        Navigator.of(context).pushNamed('/it-management/settings');
        break;
    }
  }

  void _showNotifications() {
    Navigator.of(context).pushNamed('/notifications');
  }

  void _exportTickets() async {
    // Analytics
    ITServiceLocator.analyticsService.trackEvent(
      ITAnalyticsEvent.exportCompleted,
      properties: {'type': 'tickets'},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exportando tickets...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  String _getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'abiertos';
      case TicketStatus.inProgress:
        return 'en progreso';
      case TicketStatus.resolved:
        return 'resueltos';
      case TicketStatus.closed:
        return 'cerrados';
      default:
        return '';
    }
  }
}
