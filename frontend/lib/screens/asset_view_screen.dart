import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/asset.dart';
import '../providers/asset_provider.dart';
import 'asset_detail_screen.dart';

class AssetViewScreen extends StatefulWidget {
  final String assetId;

  const AssetViewScreen({
    super.key,
    required this.assetId,
  });

  @override
  State<AssetViewScreen> createState() => _AssetViewScreenState();
}

class _AssetViewScreenState extends State<AssetViewScreen> {
  bool _isLoading = true;
  Asset? _asset;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAsset();
  }

  Future<void> _loadAsset() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final assetProvider = Provider.of<AssetProvider>(context, listen: false);
      final asset = await assetProvider.getAsset(widget.assetId);
      
      if (mounted) {
        setState(() {
          _asset = asset;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_asset?.name ?? 'Detalles del Activo'),
        actions: [
          if (_asset != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AssetDetailScreen(assetId: _asset!.id),
                  ),
                ).then((_) => _loadAsset()); // Recargar después de editar
              },
              tooltip: 'Editar Activo',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAsset,
                        child: const Text('Intentar de nuevo'),
                      ),
                    ],
                  ),
                )
              : _asset == null
                  ? const Center(child: Text('Activo no encontrado'))
                  : _buildAssetDetails(),
    );
  }

  Widget _buildAssetDetails() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con información principal
          _buildHeaderCard(),
          const SizedBox(height: 16),
          
          // Información básica
          _buildBasicInfoCard(),
          const SizedBox(height: 16),
          
          // Información técnica
          _buildTechnicalInfoCard(),
          const SizedBox(height: 16),
          
          // Información de compra
          _buildPurchaseInfoCard(),
          const SizedBox(height: 16),
          
          // Información de mantenimiento
          _buildMaintenanceInfoCard(),
          const SizedBox(height: 16),
          
          // Historial de asignaciones (placeholder)
          _buildAssignmentHistoryCard(),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(_asset!.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getAssetIcon(_asset!.assetType),
                size: 32,
                color: _getStatusColor(_asset!.status),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _asset!.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Código: ${_asset!.assetCode}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(_asset!.status),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _getStatusLabel(_asset!.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Tipo', _getAssetTypeLabel(_asset!.assetType)),
            _buildInfoRow('Descripción', _asset!.description ?? 'No especificada'),
            _buildInfoRow('Ubicación', _asset!.location ?? 'No especificada'),
            _buildInfoRow('Asignado a', _asset!.assignedTo ?? 'No asignado'),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Técnica',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Marca', _asset!.brand ?? 'No especificada'),
            _buildInfoRow('Modelo', _asset!.model ?? 'No especificado'),
            _buildInfoRow('Número de Serie', _asset!.serialNumber ?? 'No especificado'),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de Compra',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Proveedor', _asset!.supplier ?? 'No especificado'),
            _buildInfoRow('Precio de Compra', _asset!.purchasePrice != null 
                ? '\$${_asset!.purchasePrice!.toStringAsFixed(2)}' 
                : 'No especificado'),
            _buildInfoRow('Fecha de Compra', _asset!.purchaseDate != null 
                ? DateFormat('dd/MM/yyyy').format(_asset!.purchaseDate!) 
                : 'No especificada'),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de Mantenimiento',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Último Mantenimiento', _asset!.lastMaintenance != null 
                ? DateFormat('dd/MM/yyyy').format(_asset!.lastMaintenance!) 
                : 'No registrado'),
            _buildInfoRow('Próximo Mantenimiento', _asset!.nextMaintenance != null 
                ? DateFormat('dd/MM/yyyy').format(_asset!.nextMaintenance!) 
                : 'No programado'),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentHistoryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historial de Asignaciones',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Funcionalidad en desarrollo',
                style: TextStyle(color: Colors.grey),
              ),
            ),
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
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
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

  IconData _getAssetIcon(String assetType) {
    switch (assetType) {
      case 'equipo':
        return Icons.engineering;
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

  String _getAssetTypeLabel(String assetType) {
    switch (assetType) {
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
        return 'Otro';
    }
  }
}
