library logistics_asset_detail_page;

// Asset Detail Page following Clean Architecture principles
// Single Responsibility: Display detailed asset information with multiple tabs
// Dependency: Uses LogisticsAssetBloc for state management

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/logistics_asset.dart';
import '../bloc/logistics_asset_bloc.dart';
import '../bloc/logistics_asset_state.dart';
import '../bloc/logistics_asset_event.dart';
import '../widgets/asset_info_card.dart';
import '../widgets/maintenance_schedule_card.dart';
import '../widgets/failures_card.dart';
import '../widgets/parts_inventory_card.dart';

class AssetDetailPage extends StatefulWidget {
  final String assetId;

  const AssetDetailPage({super.key, required this.assetId});

  @override
  State<AssetDetailPage> createState() => _AssetDetailPageState();
}

class _AssetDetailPageState extends State<AssetDetailPage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // 8 pestañas para gestión completa del activo
    _tabController = TabController(length: 8, vsync: this);
    // Cargar datos del activo específico
    context.read<LogisticsAssetBloc>().add(LoadAssetById(widget.assetId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LogisticsAssetBloc, LogisticsAssetState>(
      builder: (context, state) {
        if (state is LogisticsAssetDetailLoading) {
          return _buildLoadingScreen();
        }

        if (state is LogisticsAssetDetailError) {
          return _buildErrorScreen(state.message);
        }

        if (state is LogisticsAssetDetailLoaded) {
          return _buildDetailScreen(state.asset);
        }

        return _buildEmptyScreen();
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cargando...'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando información del activo...'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String error) {
    final isAuthError = error.contains('credenciales') || 
                       error.contains('autenticado') ||
                       error.contains('sesión');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAuthError ? Icons.lock_outline : Icons.error, 
              color: isAuthError ? Colors.orange : Colors.red, 
              size: 48
            ),
            const SizedBox(height: 16),
            Text(
              isAuthError ? 'Autenticación Requerida' : 'Error al cargar activo',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            if (isAuthError)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login', 
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.login),
                label: const Text('Iniciar Sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              )
            else
              ElevatedButton(
                onPressed: () {
                  context.read<LogisticsAssetBloc>().add(LoadAssetById(widget.assetId));
                },
                child: const Text('Reintentar'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailScreen(LogisticsAsset asset) {

    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editAsset(asset),
            tooltip: 'Editar activo',
          ),
          _buildPopupMenu(),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'General', icon: Icon(Icons.info)),
            Tab(text: 'Mantenimiento', icon: Icon(Icons.build)),
            Tab(text: 'Fallas', icon: Icon(Icons.warning)),
            Tab(text: 'Piezas', icon: Icon(Icons.precision_manufacturing)),
            Tab(text: 'Certificaciones', icon: Icon(Icons.verified)),
            Tab(text: 'Ubicación', icon: Icon(Icons.location_on)),
            Tab(text: 'Actividades', icon: Icon(Icons.assignment)),
            Tab(text: 'Expediente', icon: Icon(Icons.folder)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralTab(asset),
          _buildMaintenanceTab(asset),
          _buildFailuresTab(asset),
          _buildPartsTab(asset),
          _buildCertificationsTab(asset),
          _buildLocationTab(asset),
          _buildActivitiesTab(asset),
          _buildDocumentsTab(asset),
        ],
      ),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  Widget _buildEmptyScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activo no encontrado'),
        backgroundColor: Colors.grey.shade700,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Activo no encontrado',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'El activo solicitado no existe o fue eliminado',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopupMenu() {
    return PopupMenuButton<String>(
      onSelected: _handleMenuSelection,
      itemBuilder: (BuildContext context) => [
        const PopupMenuItem(
          value: 'duplicate',
          child: Row(
            children: [
              Icon(Icons.copy),
              SizedBox(width: 8),
              Text('Duplicar'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'qr',
          child: Row(
            children: [
              Icon(Icons.qr_code),
              SizedBox(width: 8),
              Text('Generar QR'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'print',
          child: Row(
            children: [
              Icon(Icons.print),
              SizedBox(width: 8),
              Text('Imprimir'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(Icons.download),
              SizedBox(width: 8),
              Text('Exportar'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          onPressed: () => _showAddDialog(),
          heroTag: "add",
          backgroundColor: Colors.blue,
          tooltip: _getAddTooltip(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          onPressed: () => _emergencyAction(),
          heroTag: "emergency",
          backgroundColor: Colors.red,
          tooltip: 'Emergencia/Fuera de Servicio',
          child: const Icon(Icons.emergency, color: Colors.white),
        ),
      ],
    );
  }

  String _getAddTooltip() {
    switch (_tabController.index) {
      case 1: return 'Programar Mantenimiento';
      case 2: return 'Reportar Falla';
      case 3: return 'Agregar Pieza';
      case 4: return 'Subir Certificación';
      case 6: return 'Nueva Actividad';
      case 7: return 'Subir Documento';
      default: return 'Agregar';
    }
  }

  // ==================== PESTAÑAS ====================

  Widget _buildGeneralTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AssetInfoCard(asset: asset),
        ],
      ),
    );
  }

  Widget _buildMaintenanceTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: MaintenanceScheduleCard(asset: asset),
    );
  }

  Widget _buildFailuresTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: FailuresCard(asset: asset),
    );
  }

  Widget _buildPartsTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: PartsInventoryCard(asset: asset),
    );
  }

  Widget _buildCertificationsTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlaceholderCard('Certificaciones', Icons.verified),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Cumplimiento Normativo', Icons.gavel),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Seguro', Icons.security),
        ],
      ),
    );
  }

  Widget _buildLocationTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlaceholderCard('Ubicación Actual', Icons.location_on),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Historial de Ubicaciones', Icons.timeline),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Geocercas', Icons.location_city),
        ],
      ),
    );
  }

  Widget _buildActivitiesTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlaceholderCard('Actividades Actuales', Icons.assignment),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Historial de Actividades', Icons.history),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Utilización', Icons.analytics),
        ],
      ),
    );
  }

  Widget _buildDocumentsTab(LogisticsAsset asset) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlaceholderCard('Documentos del Activo', Icons.folder),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Manuales Técnicos', Icons.menu_book),
          const SizedBox(height: 24),
          _buildPlaceholderCard('Garantía', Icons.verified_user),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard(String title, IconData icon) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Funcionalidad en desarrollo',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ==================== MÉTODOS DE ACCIÓN ====================

  void _editAsset(LogisticsAsset asset) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editando activo: ${asset.name}')),
    );
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'duplicate':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Duplicando activo...')),
        );
        break;
      case 'qr':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Generando código QR...')),
        );
        break;
      case 'print':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Imprimiendo reporte...')),
        );
        break;
      case 'export':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exportando datos...')),
        );
        break;
    }
  }

  void _showAddDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Agregar: ${_getAddTooltip()}')),
    );
  }

  void _emergencyAction() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.emergency, color: Colors.red),
            SizedBox(width: 8),
            Text('Acción de Emergencia'),
          ],
        ),
        content: const Text(
          '¿Desea marcar este activo como fuera de servicio por emergencia?',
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
                const SnackBar(content: Text('Activo marcado como emergencia')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
