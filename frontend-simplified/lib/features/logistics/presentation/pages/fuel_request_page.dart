/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 Página de Solicitud de Combustible - SIVA ERP
/// 
/// Implementación basada en el diseño exitoso del backup con Clean Architecture
/// Adaptada para usar BLoC pattern actual

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/fuel_request_bloc.dart';
import '../widgets/asset_selection_dialog.dart';
import '../../domain/entities/fuel_request.dart';
import '../../domain/entities/asset.dart';

/// Página principal para crear solicitudes de combustible
class FuelRequestPage extends StatefulWidget {
  const FuelRequestPage({super.key});

  @override
  State<FuelRequestPage> createState() => _FuelRequestPageState();
}

class _FuelRequestPageState extends State<FuelRequestPage> {
  final List<Map<String, dynamic>> _selectedAssets = [];
  late DateTime _requestDate;
  late String _requestCode;

  @override
  void initState() {
    super.initState();
    _requestDate = DateTime.now();
    _requestCode = _generateRequestCode();
    
    // Cargar datos iniciales
    context.read<FuelRequestBloc>().add(const LoadFuelRequestData());
  }

  /// Genera código único para la solicitud
  String _generateRequestCode() {
    final now = DateTime.now();
    return 'SOL-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: BlocConsumer<FuelRequestBloc, FuelRequestState>(
        listener: (context, state) {
          if (state is FuelRequestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is FuelRequestSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Solicitud enviada correctamente'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          if (state is FuelRequestLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRequestInfoHeader(),
                const SizedBox(height: 24),
                _buildMetricsCards(),
                const SizedBox(height: 24),
                _buildAssetsSection(),
                const SizedBox(height: 32),
                _buildActionButtons(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// AppBar personalizada
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Nueva Solicitud de Combustible',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.blue[700],
      foregroundColor: Colors.white,
      elevation: 2,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () => _showHelp(),
        ),
      ],
    );
  }

  /// Header con información de la solicitud
  Widget _buildRequestInfoHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[600]!, Colors.blue[800]!],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_gas_station,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Solicitud de Combustible',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Código: $_requestCode',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(_requestDate)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tarjetas de métricas
  Widget _buildMetricsCards() {
    final totalAssets = _selectedAssets.length;
    final totalLiters = _selectedAssets.fold<double>(
      0.0,
      (sum, asset) => sum + (asset['quantity'] as double? ?? 0.0),
    );

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            'Activos',
            totalAssets.toString(),
            Icons.directions_car,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            'Total Litros',
            '${totalLiters.toStringAsFixed(1)} L',
            Icons.local_gas_station,
            Colors.green,
          ),
        ),
      ],
    );
  }

  /// Tarjeta de métrica individual
  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Sección de activos seleccionados
  Widget _buildAssetsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.list_alt, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Activos Solicitados',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showAssetSelectionDialog,
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Agregar'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue[700],
                ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          if (_selectedAssets.isEmpty)
            _buildEmptyAssetsState()
          else
            _buildAssetsList(),
        ],
      ),
    );
  }

  /// Estado vacío cuando no hay activos
  Widget _buildEmptyAssetsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.local_gas_station_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay activos agregados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega vehículos o embarcaciones para completar la solicitud',
            style: TextStyle(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAssetSelectionDialog,
            icon: const Icon(Icons.add),
            label: const Text('Agregar Primer Activo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Lista de activos seleccionados
  Widget _buildAssetsList() {
    return Column(
      children: _selectedAssets.asMap().entries.map((entry) {
        final index = entry.key;
        final assetData = entry.value;
        return _buildAssetCard(assetData, index);
      }).toList(),
    );
  }

  /// Tarjeta de activo individual
  Widget _buildAssetCard(Map<String, dynamic> assetData, int index) {
    final asset = assetData['asset'] as Asset;
    final quantity = assetData['quantity'] as double;
    final fuelType = assetData['fuelType'] as FuelType;
    final operatorName = assetData['operatorName'] as String;
    final purpose = assetData['purpose'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  asset.type == AssetType.vehicle ? Icons.directions_car : Icons.directions_boat,
                  color: Colors.blue[700],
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
                    Text(
                      '${asset.assetCode} • ${asset.type.displayName}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _removeAsset(index),
                icon: Icon(Icons.remove_circle, color: Colors.red[400]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailRow('Operador', operatorName),
                    ),
                    Expanded(
                      child: _buildDetailRow('Cantidad', '${quantity.toStringAsFixed(1)} L'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailRow('Combustible', fuelType.displayName),
                    ),
                    Expanded(
                      child: _buildDetailRow('Propósito', purpose),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Fila de detalles en tarjeta de activo
  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Botones de acción
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: Colors.grey[400]!),
            ),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _selectedAssets.isNotEmpty ? _submitRequest : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Enviar Solicitud',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  /// Muestra el diálogo de selección de activos
  Future<void> _showAssetSelectionDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AssetSelectionDialog(
        availableAssets: _getMockAssets(),
        availableEmployees: _getMockEmployees(),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedAssets.add(result);
      });
    }
  }

  /// Remueve un activo de la lista
  void _removeAsset(int index) {
    setState(() {
      _selectedAssets.removeAt(index);
    });
  }

  /// Envía la solicitud
  void _submitRequest() {
    final request = FuelRequest(
      id: '',
      requestCode: _requestCode,
      requestDate: _requestDate,
      requestedBy: 'current_user',
      status: FuelRequestStatus.pending,
      assets: _selectedAssets.map((assetData) => FuelRequestAsset(
        asset: assetData['asset'] as Asset,
        operatorId: assetData['operatorId'] as String,
        operatorName: assetData['operatorName'] as String,
        quantity: assetData['quantity'] as double,
        fuelType: assetData['fuelType'] as FuelType,
        purpose: assetData['purpose'] as String,
        notes: assetData['notes'] as String?,
      )).toList(),
      notes: null,
      totalLiters: _selectedAssets.fold<double>(
        0.0,
        (sum, asset) => sum + (asset['quantity'] as double? ?? 0.0),
      ),
    );

    context.read<FuelRequestBloc>().add(CreateFuelRequest(request));
  }

  /// Muestra ayuda
  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ayuda - Solicitud de Combustible'),
        content: const Text(
          'Para crear una solicitud:\n\n'
          '1. Agrega uno o más activos (vehículos/embarcaciones)\n'
          '2. Para cada activo, especifica:\n'
          '   • Operador responsable\n'
          '   • Cantidad de combustible\n'
          '   • Tipo de combustible\n'
          '   • Propósito del uso\n'
          '3. Revisa la información y envía la solicitud\n\n'
          'La solicitud será enviada para aprobación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  /// Datos mock de activos (temporal)
  List<Asset> _getMockAssets() {
    return [
      Asset(
        id: 'asset_1',
        assetCode: 'VEH001',
        name: 'Camión Volvo FH16',
        type: AssetType.vehicle,
        status: AssetStatus.available,
        fuelType: 'diesel',
        fuelCapacity: 400.0,
        licensePlate: 'ABC-123',
        location: 'Almacén Central',
      ),
      Asset(
        id: 'asset_2',
        assetCode: 'VEH002',
        name: 'Pickup Toyota Hilux',
        type: AssetType.vehicle,
        status: AssetStatus.available,
        fuelType: 'gasoline',
        fuelCapacity: 80.0,
        licensePlate: 'DEF-456',
        location: 'Oficina Principal',
      ),
      Asset(
        id: 'asset_3',
        assetCode: 'EMB001',
        name: 'Lancha Yamaha 150HP',
        type: AssetType.boat,
        status: AssetStatus.available,
        fuelType: 'gasoline',
        fuelCapacity: 200.0,
        location: 'Puerto Fluvial',
      ),
    ];
  }

  /// Datos mock de empleados (temporal)
  List<Map<String, String>> _getMockEmployees() {
    return [
      {'id': 'emp_1', 'name': 'Juan Pérez', 'employeeId': 'EMP001'},
      {'id': 'emp_2', 'name': 'María González', 'employeeId': 'EMP002'},
      {'id': 'emp_3', 'name': 'Carlos López', 'employeeId': 'EMP003'},
      {'id': 'emp_4', 'name': 'Ana Rodríguez', 'employeeId': 'EMP004'},
    ];
  }
}
