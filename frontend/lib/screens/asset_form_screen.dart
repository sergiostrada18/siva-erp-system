import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../providers/asset_provider.dart';
import '../widgets/common_widgets.dart' as widgets;

class AssetFormScreen extends StatefulWidget {
  final Asset? asset;

  const AssetFormScreen({super.key, this.asset});

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _assetCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _supplierController = TextEditingController();
  final _modelController = TextEditingController();
  final _brandController = TextEditingController();

  String _selectedAssetType = 'equipo';
  String _selectedStatus = 'disponible';
  DateTime? _purchaseDate;
  DateTime? _nextMaintenanceDate;
  bool _isLoading = false;

  final List<String> _assetTypes = [
    'equipo',
    'herramienta',
    'equipo_computo',
    'vehiculo',
    'mobiliario',
  ];

  final List<String> _statusOptions = [
    'disponible',
    'en_uso',
    'mantenimiento',
    'fuera_de_servicio',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.asset != null) {
      _populateForm();
    }
  }

  void _populateForm() {
    final asset = widget.asset!;
    _nameController.text = asset.name;
    _assetCodeController.text = asset.assetCode;
    _descriptionController.text = asset.description ?? '';
    _locationController.text = asset.location ?? '';
    _purchasePriceController.text = asset.purchasePrice?.toString() ?? '';
    _serialNumberController.text = asset.serialNumber ?? '';
    _supplierController.text = asset.supplier ?? '';
    _modelController.text = asset.model ?? '';
    _brandController.text = asset.brand ?? '';
    _selectedAssetType = asset.assetType;
    _selectedStatus = asset.status;
    _purchaseDate = asset.purchaseDate;
    _nextMaintenanceDate = asset.nextMaintenance;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset == null ? 'Nuevo Activo' : 'Editar Activo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveAsset,
            child: Text(
              'GUARDAR',
              style: TextStyle(
                color: _isLoading ? Colors.grey : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const widgets.LoadingWidget(message: 'Guardando activo...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildBasicInfoSection(),
                    const SizedBox(height: 24),
                    _buildTechnicalInfoSection(),
                    const SizedBox(height: 24),
                    _buildFinancialInfoSection(),
                    const SizedBox(height: 24),
                    _buildDatesSection(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del Activo *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.inventory),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingrese el nombre del activo';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _assetCodeController,
              decoration: const InputDecoration(
                labelText: 'Código del Activo *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.qr_code),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingrese el código del activo';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedAssetType,
              decoration: const InputDecoration(
                labelText: 'Tipo de Activo *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _assetTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getAssetTypeLabel(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAssetType = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Estado *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.info),
              ),
              items: _statusOptions.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_getStatusLabel(status)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Ubicación',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Técnica',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _serialNumberController,
              decoration: const InputDecoration(
                labelText: 'Número de Serie',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.confirmation_number),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: 'Marca',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Modelo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Financiera',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _purchasePriceController,
              decoration: const InputDecoration(
                labelText: 'Precio de Compra',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _supplierController,
              decoration: const InputDecoration(
                labelText: 'Proveedor',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fechas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectPurchaseDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha de Compra',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _purchaseDate != null
                      ? '${_purchaseDate!.day}/${_purchaseDate!.month}/${_purchaseDate!.year}'
                      : 'Seleccionar fecha',
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectNextMaintenanceDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Próximo Mantenimiento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.event_available),
                ),
                child: Text(
                  _nextMaintenanceDate != null
                      ? '${_nextMaintenanceDate!.day}/${_nextMaintenanceDate!.month}/${_nextMaintenanceDate!.year}'
                      : 'Seleccionar fecha',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectPurchaseDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
      });
    }
  }

  Future<void> _selectNextMaintenanceDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _nextMaintenanceDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _nextMaintenanceDate) {
      setState(() {
        _nextMaintenanceDate = picked;
      });
    }
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final asset = Asset(
        id: widget.asset?.id ?? '',
        name: _nameController.text,
        assetCode: _assetCodeController.text,
        assetType: _selectedAssetType,
        status: _selectedStatus,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        location: _locationController.text.isEmpty ? null : _locationController.text,
        purchasePrice: _purchasePriceController.text.isEmpty 
            ? null : double.tryParse(_purchasePriceController.text),
        serialNumber: _serialNumberController.text.isEmpty ? null : _serialNumberController.text,
        supplier: _supplierController.text.isEmpty ? null : _supplierController.text,
        model: _modelController.text.isEmpty ? null : _modelController.text,
        brand: _brandController.text.isEmpty ? null : _brandController.text,
        purchaseDate: _purchaseDate,
        nextMaintenance: _nextMaintenanceDate,
        createdAt: widget.asset?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = Provider.of<AssetProvider>(context, listen: false);
      
      if (widget.asset == null) {
        await provider.createAsset(asset);
      } else {
        await provider.updateAsset(asset);
      }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.asset == null 
                ? 'Activo creado exitosamente' 
                : 'Activo actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar el activo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
      case 'fuera_de_servicio':
        return 'Fuera de servicio';
      default:
        return status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _assetCodeController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _purchasePriceController.dispose();
    _serialNumberController.dispose();
    _supplierController.dispose();
    _modelController.dispose();
    _brandController.dispose();
    super.dispose();
  }
}
