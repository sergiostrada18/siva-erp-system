import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/asset.dart';
import '../providers/asset_provider.dart';

class AssetDetailScreen extends StatefulWidget {
  final String? assetId;
  final Asset? asset;

  const AssetDetailScreen({
    super.key,
    this.assetId,
    this.asset,
  });

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _assetCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _locationController = TextEditingController();
  final _supplierController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  
  String _selectedAssetType = 'equipo';
  String _selectedStatus = 'disponible';
  DateTime? _purchaseDate;
  DateTime? _lastMaintenance;
  DateTime? _nextMaintenance;
  
  bool _isLoading = false;
  Asset? _currentAsset;

  final List<String> _assetTypes = [
    'equipo',
    'herramienta',
    'vehiculo',
    'mobiliario',
    'electronico',
    'otro'
  ];

  final List<String> _statuses = [
    'disponible',
    'en_uso',
    'mantenimiento',
    'reparacion',
    'retirado'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.asset != null) {
      _loadAssetData(widget.asset!);
    } else if (widget.assetId != null) {
      _loadAsset();
    }
  }

  Future<void> _loadAsset() async {
    if (widget.assetId == null) return;
    
    setState(() {
      _isLoading = true;
    });

    final assetProvider = Provider.of<AssetProvider>(context, listen: false);
    final asset = await assetProvider.getAsset(widget.assetId!);
    
    if (asset != null) {
      _loadAssetData(asset);
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _loadAssetData(Asset asset) {
    _currentAsset = asset;
    _nameController.text = asset.name;
    _assetCodeController.text = asset.assetCode;
    _descriptionController.text = asset.description ?? '';
    _brandController.text = asset.brand ?? '';
    _modelController.text = asset.model ?? '';
    _serialNumberController.text = asset.serialNumber ?? '';
    _locationController.text = asset.location ?? '';
    _supplierController.text = asset.supplier ?? '';
    _purchasePriceController.text = asset.purchasePrice?.toString() ?? '';
    _selectedAssetType = asset.assetType;
    _selectedStatus = asset.status;
    _purchaseDate = asset.purchaseDate;
    _lastMaintenance = asset.lastMaintenance;
    _nextMaintenance = asset.nextMaintenance;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _assetCodeController.dispose();
    _descriptionController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialNumberController.dispose();
    _locationController.dispose();
    _supplierController.dispose();
    _purchasePriceController.dispose();
    super.dispose();
  }

  Future<void> _saveAsset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final assetProvider = Provider.of<AssetProvider>(context, listen: false);
    
    final asset = Asset(
      id: _currentAsset?.id ?? '',
      assetCode: _assetCodeController.text,
      name: _nameController.text,
      description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      assetType: _selectedAssetType,
      brand: _brandController.text.isEmpty ? null : _brandController.text,
      model: _modelController.text.isEmpty ? null : _modelController.text,
      serialNumber: _serialNumberController.text.isEmpty ? null : _serialNumberController.text,
      status: _selectedStatus,
      location: _locationController.text.isEmpty ? null : _locationController.text,
      assignedTo: null, // TODO: Implement assignment
      purchasePrice: _purchasePriceController.text.isEmpty 
          ? null 
          : double.tryParse(_purchasePriceController.text),
      purchaseDate: _purchaseDate,
      supplier: _supplierController.text.isEmpty ? null : _supplierController.text,
      lastMaintenance: _lastMaintenance,
      nextMaintenance: _nextMaintenance,
      createdAt: _currentAsset?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await assetProvider.createAsset(asset);
    
    setState(() {
      _isLoading = false;
    });

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activo guardado exitosamente')),
      );
      context.go('/dashboard/assets');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentAsset == null ? 'Nuevo Activo' : 'Editar Activo'),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveAsset,
              child: const Text('Guardar'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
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
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Nombre *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa el nombre del activo';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _assetCodeController,
                              decoration: const InputDecoration(
                                labelText: 'Código de Activo *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa el código del activo';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _selectedAssetType,
                              decoration: const InputDecoration(
                                labelText: 'Tipo de Activo',
                                border: OutlineInputBorder(),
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
                                labelText: 'Estado',
                                border: OutlineInputBorder(),
                              ),
                              items: _statuses.map((status) {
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
                              ),
                              maxLines: 3,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _locationController,
                              decoration: const InputDecoration(
                                labelText: 'Ubicación',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Technical Details
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detalles Técnicos',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _brandController,
                              decoration: const InputDecoration(
                                labelText: 'Marca',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _modelController,
                              decoration: const InputDecoration(
                                labelText: 'Modelo',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _serialNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Número de Serie',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Purchase Information
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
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
                            TextFormField(
                              controller: _purchasePriceController,
                              decoration: const InputDecoration(
                                labelText: 'Precio de Compra',
                                border: OutlineInputBorder(),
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
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  String _getAssetTypeLabel(String type) {
    switch (type) {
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
      case 'otro':
        return 'Otro';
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
      case 'reparacion':
        return 'Reparación';
      case 'retirado':
        return 'Retirado';
      default:
        return status;
    }
  }
}
