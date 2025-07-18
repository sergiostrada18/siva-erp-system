// 🎛️ IT Management Module - IT Asset Filter Drawer Widget
// Drawer lateral para filtros avanzados de activos IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/it_asset_cubit.dart';
import '../../domain/entities/it_asset.dart';

class ITAssetFilterDrawer extends StatefulWidget {
  const ITAssetFilterDrawer({Key? key}) : super(key: key);

  @override
  State<ITAssetFilterDrawer> createState() => _ITAssetFilterDrawerState();
}

class _ITAssetFilterDrawerState extends State<ITAssetFilterDrawer> {
  ITAssetType? _selectedType;
  AssetStatus? _selectedStatus;
  String? _selectedBrand;
  String? _selectedLocation;
  bool? _isAssigned;
  bool? _warrantyExpired;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.primary,
              child: Row(
                children: [
                  Icon(
                    Icons.filter_list,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Filtros Avanzados',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            // Filtros
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Tipo de activo
                  _buildFilterSection(
                    'Tipo de Activo',
                    DropdownButton<ITAssetType?>(
                      value: _selectedType,
                      isExpanded: true,
                      hint: const Text('Seleccionar tipo'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Todos')),
                        ...ITAssetType.values.map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(_getTypeDisplayName(type)),
                        )),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value;
                        });
                      },
                    ),
                  ),
                  
                  // Estado
                  _buildFilterSection(
                    'Estado',
                    DropdownButton<AssetStatus?>(
                      value: _selectedStatus,
                      isExpanded: true,
                      hint: const Text('Seleccionar estado'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Todos')),
                        ...AssetStatus.values.map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(_getStatusDisplayName(status)),
                        )),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value;
                        });
                      },
                    ),
                  ),
                  
                  // Asignación
                  _buildFilterSection(
                    'Asignación',
                    Column(
                      children: [
                        RadioListTile<bool?>(
                          title: const Text('Todos'),
                          value: null,
                          groupValue: _isAssigned,
                          onChanged: (value) {
                            setState(() {
                              _isAssigned = value;
                            });
                          },
                        ),
                        RadioListTile<bool?>(
                          title: const Text('Asignados'),
                          value: true,
                          groupValue: _isAssigned,
                          onChanged: (value) {
                            setState(() {
                              _isAssigned = value;
                            });
                          },
                        ),
                        RadioListTile<bool?>(
                          title: const Text('No asignados'),
                          value: false,
                          groupValue: _isAssigned,
                          onChanged: (value) {
                            setState(() {
                              _isAssigned = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  // Garantía
                  _buildFilterSection(
                    'Garantía',
                    SwitchListTile(
                      title: const Text('Solo garantía vencida'),
                      value: _warrantyExpired ?? false,
                      onChanged: (value) {
                        setState(() {
                          _warrantyExpired = value ? true : null;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // Botones de acción
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearFilters,
                      child: const Text('Limpiar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      child: const Text('Aplicar'),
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

  Widget _buildFilterSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        child,
        const Divider(height: 32),
      ],
    );
  }

  void _applyFilters() {
    final filters = <String, dynamic>{};
    
    if (_selectedType != null) {
      filters['type'] = _selectedType.toString();
    }
    
    if (_selectedStatus != null) {
      filters['status'] = _selectedStatus.toString();
    }
    
    if (_selectedBrand != null && _selectedBrand!.isNotEmpty) {
      filters['brand'] = _selectedBrand;
    }
    
    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      filters['location'] = _selectedLocation;
    }
    
    if (_isAssigned != null) {
      filters['assigned'] = _isAssigned;
    }
    
    if (_warrantyExpired != null) {
      filters['warrantyExpired'] = _warrantyExpired;
    }
    
    context.read<ITAssetCubit>().applyFilters(filters);
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _selectedStatus = null;
      _selectedBrand = null;
      _selectedLocation = null;
      _isAssigned = null;
      _warrantyExpired = null;
    });
    
    context.read<ITAssetCubit>().clearFilters();
    Navigator.pop(context);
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
