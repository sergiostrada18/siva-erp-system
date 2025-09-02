/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 Diálogo para selección de activos - SIVA ERP
/// 
/// Widget reutilizable para seleccionar activos y configurar
/// detalles de la solicitud de combustible.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/asset.dart';
import '../../domain/entities/fuel_request.dart';

/// Diálogo para seleccionar y configurar un activo para la solicitud
class AssetSelectionDialog extends StatefulWidget {
  final List<Asset> availableAssets;
  final List<Map<String, String>> availableEmployees;

  const AssetSelectionDialog({
    super.key,
    required this.availableAssets,
    required this.availableEmployees,
  });

  @override
  State<AssetSelectionDialog> createState() => _AssetSelectionDialogState();
}

class _AssetSelectionDialogState extends State<AssetSelectionDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores
  final _quantityController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();
  
  // Valores seleccionados
  Asset? _selectedAsset;
  Map<String, String>? _selectedEmployee;
  FuelType _selectedFuelType = FuelType.gasoline;
  
  // Estado de validación
  bool _isValid = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildForm(),
              ),
            ),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  /// Construye el header del diálogo
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue[700],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_gas_station,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Agregar Activo a Solicitud',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// Construye el formulario principal
  Widget _buildForm() {
    return Form(
      key: _formKey,
      onChanged: _validateForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAssetDropdown(),
          const SizedBox(height: 20),
          _buildEmployeeDropdown(),
          const SizedBox(height: 20),
          _buildQuantityField(),
          const SizedBox(height: 20),
          _buildFuelTypeDropdown(),
          const SizedBox(height: 20),
          _buildPurposeField(),
          const SizedBox(height: 20),
          _buildNotesField(),
          if (_selectedAsset != null) ...[
            const SizedBox(height: 20),
            _buildAssetInfo(),
          ],
        ],
      ),
    );
  }

  /// Dropdown para seleccionar activo
  Widget _buildAssetDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vehículo/Embarcación *',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Asset>(
          value: _selectedAsset,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Seleccione un activo',
            prefixIcon: Icon(Icons.directions_car),
          ),
          items: widget.availableAssets.map((asset) => DropdownMenuItem(
            value: asset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  asset.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  '${asset.assetCode} • ${asset.type.displayName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          )).toList(),
          onChanged: (asset) {
            setState(() {
              _selectedAsset = asset;
              // Auto-seleccionar tipo de combustible si el activo lo tiene
              if (asset?.fuelType != null) {
                _selectedFuelType = _parseFuelType(asset!.fuelType!);
              }
            });
          },
          validator: (value) => value == null ? 'Debe seleccionar un activo' : null,
        ),
      ],
    );
  }

  /// Dropdown para seleccionar empleado
  Widget _buildEmployeeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Operador/Solicitante *',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Map<String, String>>(
          value: _selectedEmployee,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Seleccione un empleado',
            prefixIcon: Icon(Icons.person),
          ),
          items: widget.availableEmployees.map((employee) => DropdownMenuItem(
            value: employee,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  employee['name']!,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  'ID: ${employee['employeeId']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          )).toList(),
          onChanged: (employee) {
            setState(() {
              _selectedEmployee = employee;
            });
          },
          validator: (value) => value == null ? 'Debe seleccionar un empleado' : null,
        ),
      ],
    );
  }

  /// Campo para cantidad de combustible
  Widget _buildQuantityField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cantidad de Litros *',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _quantityController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Ej: 50.5',
            prefixIcon: Icon(Icons.local_gas_station),
            suffixText: 'L',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Debe ingresar la cantidad';
            }
            final quantity = double.tryParse(value);
            if (quantity == null || quantity <= 0) {
              return 'Debe ser un número válido mayor a 0';
            }
            if (_selectedAsset?.fuelCapacity != null && quantity > _selectedAsset!.fuelCapacity!) {
              return 'Excede la capacidad del tanque (${_selectedAsset!.fuelCapacity} L)';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Dropdown para tipo de combustible
  Widget _buildFuelTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de Combustible *',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<FuelType>(
          value: _selectedFuelType,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.oil_barrel),
          ),
          items: FuelType.values.map((type) => DropdownMenuItem(
            value: type,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _getFuelTypeColor(type),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(type.displayName),
              ],
            ),
          )).toList(),
          onChanged: (type) {
            setState(() {
              _selectedFuelType = type!;
            });
          },
        ),
      ],
    );
  }

  /// Campo para propósito
  Widget _buildPurposeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Propósito/Justificación *',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _purposeController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Ej: Transporte de materiales a obra',
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 2,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Debe especificar el propósito';
            }
            if (value.trim().length < 10) {
              return 'El propósito debe tener al menos 10 caracteres';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Campo para notas adicionales
  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Notas Adicionales',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Observaciones adicionales (opcional)',
            prefixIcon: Icon(Icons.note),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  /// Información del activo seleccionado
  Widget _buildAssetInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue[700], size: 20),
              const SizedBox(width: 8),
              Text(
                'Información del Activo',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Código', _selectedAsset!.assetCode),
          _buildInfoRow('Tipo', _selectedAsset!.type.displayName),
          _buildInfoRow('Estado', _selectedAsset!.status.displayName),
          if (_selectedAsset!.location != null)
            _buildInfoRow('Ubicación', _selectedAsset!.location!),
          if (_selectedAsset!.fuelCapacity != null)
            _buildInfoRow('Capacidad', '${_selectedAsset!.fuelCapacity} L'),
          if (_selectedAsset!.licensePlate != null)
            _buildInfoRow('Placa', _selectedAsset!.licensePlate!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// Construye los botones de acción
  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isValid ? _submitForm : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
              ),
              child: const Text('Agregar'),
            ),
          ),
        ],
      ),
    );
  }

  /// Valida el formulario
  void _validateForm() {
    setState(() {
      _isValid = _formKey.currentState?.validate() ?? false;
    });
  }

  /// Envía el formulario
  void _submitForm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final quantity = double.tryParse(_quantityController.text) ?? 0.0;
    
    final result = {
      'asset': _selectedAsset!,
      'operatorId': _selectedEmployee!['id']!,
      'operatorName': _selectedEmployee!['name']!,
      'quantity': quantity,
      'fuelType': _selectedFuelType,
      'purpose': _purposeController.text.trim(),
      'notes': _notesController.text.trim().isNotEmpty 
          ? _notesController.text.trim() 
          : null,
    };

    Navigator.of(context).pop(result);
  }

  /// Parsea string de tipo de combustible a enum
  FuelType _parseFuelType(String fuelTypeStr) {
    switch (fuelTypeStr.toLowerCase()) {
      case 'gasoline':
      case 'gasolina':
        return FuelType.gasoline;
      case 'diesel':
        return FuelType.diesel;
      case 'gas':
        return FuelType.gas;
      case 'electric':
      case 'electrico':
      case 'eléctrico':
        return FuelType.electric;
      default:
        return FuelType.gasoline;
    }
  }

  /// Obtiene color para tipo de combustible
  Color _getFuelTypeColor(FuelType type) {
    switch (type) {
      case FuelType.gasoline:
        return Colors.red;
      case FuelType.diesel:
        return Colors.orange;
      case FuelType.gas:
        return Colors.blue;
      case FuelType.electric:
        return Colors.green;
    }
  }
}
