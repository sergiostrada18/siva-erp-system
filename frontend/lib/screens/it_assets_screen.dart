import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/it_asset.dart';
import '../providers/it_provider.dart';

class ITAssetsScreen extends StatefulWidget {
  const ITAssetsScreen({super.key});

  @override
  State<ITAssetsScreen> createState() => _ITAssetsScreenState();
}

class _ITAssetsScreenState extends State<ITAssetsScreen> {
  String _searchQuery = '';
  String? _selectedType;
  String? _selectedStatus;

  final List<String> _assetTypes = [
    'servidor',
    'computadora',
    'laptop',
    'impresora',
    'switch',
    'router',
    'telefono',
    'tablet',
    'monitor',
    'otro'
  ];

  final List<String> _assetStatuses = [
    'activo',
    'inactivo',
    'mantenimiento',
    'descontinuado'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ITProvider>().loadAssets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header mejorado
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activos de TI',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestiona equipos de tecnología e infraestructura',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showAssetDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Nuevo Activo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => context.read<ITProvider>().loadAssets(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualizar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Search and filter bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar activos...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Tipo',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        value: _selectedType,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Todos los tipos'),
                          ),
                          ..._assetTypes.map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        value: _selectedStatus,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Todos los estados'),
                          ),
                          ..._assetStatuses.map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Assets list
          Expanded(
            child: Consumer<ITProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingAssets) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error al cargar activos',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.loadAssets(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredAssets = _filterAssets(provider.assets);

                if (filteredAssets.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No hay activos disponibles',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredAssets.length,
                  itemBuilder: (context, index) {
                    final asset = filteredAssets[index];
                    return _buildAssetCard(asset);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<ITAsset> _filterAssets(List<ITAsset> assets) {
    return assets.where((asset) {
      final matchesSearch = _searchQuery.isEmpty ||
          asset.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          asset.manufacturer.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          asset.model.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesType = _selectedType == null || asset.assetType == _selectedType;
      final matchesStatus = _selectedStatus == null || asset.status == _selectedStatus;

      return matchesSearch && matchesType && matchesStatus;
    }).toList();
  }

  Widget _buildAssetCard(ITAsset asset) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(asset.status),
          child: Icon(
            _getAssetIcon(asset.assetType),
            color: Colors.white,
          ),
        ),
        title: Text(
          asset.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${asset.manufacturer} ${asset.model}'),
            Text(
              'Tipo: ${asset.assetType.toUpperCase()} • Estado: ${asset.status.toUpperCase()}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'Ubicación: ${asset.location}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showAssetDialog(asset: asset);
                break;
              case 'delete':
                _showDeleteDialog(asset);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar'),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _showAssetDetails(asset),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'activo':
        return Colors.green;
      case 'inactivo':
        return Colors.grey;
      case 'mantenimiento':
        return Colors.orange;
      case 'descontinuado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getAssetIcon(String type) {
    switch (type) {
      case 'servidor':
        return Icons.dns;
      case 'computadora':
        return Icons.computer;
      case 'laptop':
        return Icons.laptop;
      case 'impresora':
        return Icons.print;
      case 'switch':
      case 'router':
        return Icons.router;
      case 'telefono':
        return Icons.phone;
      case 'tablet':
        return Icons.tablet;
      case 'monitor':
        return Icons.monitor;
      default:
        return Icons.devices;
    }
  }

  void _showAssetDialog({ITAsset? asset}) {
    showDialog(
      context: context,
      builder: (context) => AssetFormDialog(asset: asset),
    );
  }

  void _showAssetDetails(ITAsset asset) {
    showDialog(
      context: context,
      builder: (context) => AssetDetailsDialog(asset: asset),
    );
  }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  void _showDeleteDialog(ITAsset asset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Activo'),
        content: Text('¿Está seguro de que desea eliminar "${asset.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<ITProvider>().deleteAsset(asset.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// Asset Form Dialog
class AssetFormDialog extends StatefulWidget {
  final ITAsset? asset;

  const AssetFormDialog({super.key, this.asset});

  @override
  State<AssetFormDialog> createState() => _AssetFormDialogState();
}

class _AssetFormDialogState extends State<AssetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _manufacturerController;
  late TextEditingController _modelController;
  late TextEditingController _assetCodeController;
  late TextEditingController _locationController;
  String _selectedType = 'computadora';
  String _selectedStatus = 'activo';

  final List<String> _assetTypes = [
    'servidor',
    'computadora',
    'laptop',
    'impresora',
    'switch',
    'router',
    'telefono',
    'tablet',
    'monitor',
    'otro'
  ];

  final List<String> _assetStatuses = [
    'activo',
    'inactivo',
    'mantenimiento',
    'descontinuado'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.asset?.name ?? '');
    _manufacturerController = TextEditingController(text: widget.asset?.manufacturer ?? '');
    _modelController = TextEditingController(text: widget.asset?.model ?? '');
    _assetCodeController = TextEditingController(text: widget.asset?.assetCode ?? '');
    _locationController = TextEditingController(text: widget.asset?.location ?? '');
    _selectedType = widget.asset?.assetType ?? 'computadora';
    _selectedStatus = widget.asset?.status ?? 'activo';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _assetCodeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.asset == null ? 'Nuevo Activo' : 'Editar Activo'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Activo *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el nombre';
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
                      return 'Por favor ingrese el código';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Activo *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedType,
                  items: _assetTypes.map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(type.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _manufacturerController,
                  decoration: const InputDecoration(
                    labelText: 'Fabricante *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el fabricante';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _modelController,
                  decoration: const InputDecoration(
                    labelText: 'Modelo *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el modelo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Ubicación *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese la ubicación';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Estado *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedStatus,
                  items: _assetStatuses.map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saveAsset,
          child: Text(widget.asset == null ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }

  void _saveAsset() {
    if (_formKey.currentState!.validate()) {
      final asset = ITAsset(
        id: widget.asset?.id ?? '',
        assetCode: _assetCodeController.text,
        name: _nameController.text,
        assetType: _selectedType,
        manufacturer: _manufacturerController.text,
        model: _modelController.text,
        status: _selectedStatus,
        location: _locationController.text,
        createdAt: widget.asset?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        createdBy: widget.asset?.createdBy ?? 'current_user',
      );

      if (widget.asset == null) {
        context.read<ITProvider>().createAsset(asset);
      } else {
        context.read<ITProvider>().updateAsset(widget.asset!.id, asset);
      }

      Navigator.of(context).pop();
    }
  }
}

// Asset Details Dialog
class AssetDetailsDialog extends StatelessWidget {
  final ITAsset asset;

  const AssetDetailsDialog({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(asset.name),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Código', asset.assetCode),
            _buildDetailRow('Tipo', asset.assetType.toUpperCase()),
            _buildDetailRow('Fabricante', asset.manufacturer),
            _buildDetailRow('Modelo', asset.model),
            _buildDetailRow('Estado', asset.status.toUpperCase()),
            _buildDetailRow('Ubicación', asset.location),
            _buildDetailRow('Creado', asset.createdAt.toString().split('.')[0]),
            _buildDetailRow('Actualizado', asset.updatedAt.toString().split('.')[0]),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
