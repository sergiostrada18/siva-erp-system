// 📝 IT Management Module - IT Asset Form Page
// Página para crear/editar activos IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/it_asset_cubit.dart';
import '../bloc/it_asset_state.dart';
import '../../domain/entities/it_asset.dart';

class ITAssetFormPage extends StatelessWidget {
  final ITAsset? asset;

  const ITAssetFormPage({
    Key? key,
    this.asset,
  }) : super(key: key);

  bool get isEditing => asset != null;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<ITAssetCubit>(),
      child: ITAssetFormView(asset: asset),
    );
  }
}

class ITAssetFormView extends StatefulWidget {
  final ITAsset? asset;

  const ITAssetFormView({
    Key? key,
    this.asset,
  }) : super(key: key);

  bool get isEditing => asset != null;

  @override
  State<ITAssetFormView> createState() => _ITAssetFormViewState();
}

class _ITAssetFormViewState extends State<ITAssetFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _modelController = TextEditingController();
  final _brandController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  ITAssetType _selectedType = ITAssetType.computer;
  AssetStatus _selectedStatus = AssetStatus.active;
  bool _isProtectedByUPS = false;
  bool _isProtectedByRegulator = false;

  @override
  void initState() {
    super.initState();
    if (widget.asset != null) {
      _loadAssetData();
    }
  }

  void _loadAssetData() {
    final asset = widget.asset!;
    _nameController.text = asset.name;
    _modelController.text = asset.model;
    _brandController.text = asset.brand;
    _serialNumberController.text = asset.serialNumber;
    _locationController.text = asset.location ?? '';
    _descriptionController.text = asset.description ?? '';
    _selectedType = asset.type;
    _selectedStatus = asset.status;
    _isProtectedByUPS = asset.isProtectedByUPS;
    _isProtectedByRegulator = asset.isProtectedByRegulator;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _brandController.dispose();
    _serialNumberController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Activo' : 'Nuevo Activo'),
        actions: [
          TextButton(
            onPressed: _saveAsset,
            child: const Text('Guardar'),
          ),
        ],
      ),
      body: BlocListener<ITAssetCubit, ITAssetState>(
        listener: (context, state) {
          if (state is ITAssetOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is ITAssetError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Información básica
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
                          labelText: 'Nombre del activo *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'El nombre es requerido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _brandController,
                              decoration: const InputDecoration(
                                labelText: 'Marca *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'La marca es requerida';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _modelController,
                              decoration: const InputDecoration(
                                labelText: 'Modelo *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'El modelo es requerido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _serialNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Número de serie *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'El número de serie es requerido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<ITAssetType>(
                              value: _selectedType,
                              decoration: const InputDecoration(
                                labelText: 'Tipo *',
                                border: OutlineInputBorder(),
                              ),
                              items: ITAssetType.values.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(_getTypeDisplayName(type)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedType = value;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<AssetStatus>(
                              value: _selectedStatus,
                              decoration: const InputDecoration(
                                labelText: 'Estado *',
                                border: OutlineInputBorder(),
                              ),
                              items: AssetStatus.values.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(_getStatusDisplayName(status)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedStatus = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Ubicación y descripción
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detalles Adicionales',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          border: OutlineInputBorder(),
                        ),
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
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Protección
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Protección Eléctrica',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      SwitchListTile(
                        title: const Text('Protegido por UPS'),
                        subtitle: const Text('El activo está conectado a un UPS'),
                        value: _isProtectedByUPS,
                        onChanged: (value) {
                          setState(() {
                            _isProtectedByUPS = value;
                          });
                        },
                      ),
                      
                      SwitchListTile(
                        title: const Text('Protegido por regulador'),
                        subtitle: const Text('El activo está conectado a un regulador de voltaje'),
                        value: _isProtectedByRegulator,
                        onChanged: (value) {
                          setState(() {
                            _isProtectedByRegulator = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Botones de acción
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveAsset,
                      child: Text(widget.isEditing ? 'Actualizar' : 'Crear'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveAsset() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final now = DateTime.now();
    
    final newAsset = ITAsset(
      id: widget.asset?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      model: _modelController.text.trim(),
      brand: _brandController.text.trim(),
      serialNumber: _serialNumberController.text.trim(),
      type: _selectedType,
      status: _selectedStatus,
      description: _descriptionController.text.trim().isNotEmpty 
          ? _descriptionController.text.trim() 
          : null,
      location: _locationController.text.trim().isNotEmpty 
          ? _locationController.text.trim() 
          : null,
      isProtectedByUPS: _isProtectedByUPS,
      isProtectedByRegulator: _isProtectedByRegulator,
      createdAt: widget.asset?.createdAt ?? now,
      updatedAt: now,
      createdBy: widget.asset?.createdBy ?? 'Usuario Actual', // TODO: Obtener usuario actual
      lastModifiedBy: widget.isEditing ? 'Usuario Actual' : null, // TODO: Obtener usuario actual
    );

    if (widget.isEditing) {
      context.read<ITAssetCubit>().updateAsset(widget.asset!.id, newAsset);
    } else {
      context.read<ITAssetCubit>().createAsset(newAsset);
    }
  }

  String _getTypeDisplayName(ITAssetType type) {
    switch (type) {
      case ITAssetType.computer:
        return 'Computadora';
      case ITAssetType.laptop:
        return 'Laptop';
      case ITAssetType.server:
        return 'Servidor';
      case ITAssetType.printer:
        return 'Impresora';
      case ITAssetType.camera:
        return 'Cámara';
      case ITAssetType.network:
        return 'Equipo de red';
      case ITAssetType.mobile:
        return 'Móvil';
      case ITAssetType.tablet:
        return 'Tablet';
      case ITAssetType.monitor:
        return 'Monitor';
      case ITAssetType.ups:
        return 'UPS';
      case ITAssetType.other:
        return 'Otro';
    }
  }

  String _getStatusDisplayName(AssetStatus status) {
    switch (status) {
      case AssetStatus.active:
        return 'Activo';
      case AssetStatus.inactive:
        return 'Inactivo';
      case AssetStatus.maintenance:
        return 'Mantenimiento';
      case AssetStatus.damaged:
        return 'Dañado';
      case AssetStatus.retired:
        return 'Retirado';
      case AssetStatus.assigned:
        return 'Asignado';
      case AssetStatus.available:
        return 'Disponible';
    }
  }
}
