import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/it_consumable.dart';
import '../providers/it_provider.dart';

class ITConsumablesScreen extends StatefulWidget {
  const ITConsumablesScreen({super.key});

  @override
  State<ITConsumablesScreen> createState() => _ITConsumablesScreenState();
}

class _ITConsumablesScreenState extends State<ITConsumablesScreen> {
  String _searchQuery = '';
  String? _selectedCategory;
  bool _lowStockOnly = false;

  final List<String> _categories = [
    'cables',
    'conectores',
    'memoria',
    'almacenamiento',
    'tinta',
    'papel',
    'otros'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ITProvider>().loadConsumables();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumibles de TI'),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showConsumableDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ITProvider>().loadConsumables(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar consumibles...',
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
                          labelText: 'Categoría',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        value: _selectedCategory,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Todas las categorías'),
                          ),
                          ..._categories.map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text('Solo stock bajo'),
                        value: _lowStockOnly,
                        onChanged: (value) {
                          setState(() {
                            _lowStockOnly = value ?? false;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Consumables list
          Expanded(
            child: Consumer<ITProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingConsumables) {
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
                          'Error al cargar consumibles',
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
                          onPressed: () => provider.loadConsumables(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredConsumables = _filterConsumables(provider.consumables);

                if (filteredConsumables.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No hay consumibles disponibles',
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
                  itemCount: filteredConsumables.length,
                  itemBuilder: (context, index) {
                    final consumable = filteredConsumables[index];
                    return _buildConsumableCard(consumable);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<ITConsumable> _filterConsumables(List<ITConsumable> consumables) {
    return consumables.where((consumable) {
      final matchesSearch = _searchQuery.isEmpty ||
          consumable.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          consumable.brand.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == null || consumable.category == _selectedCategory;
      final matchesLowStock = !_lowStockOnly || consumable.currentStock <= consumable.minimumStock;

      return matchesSearch && matchesCategory && matchesLowStock;
    }).toList();
  }

  Widget _buildConsumableCard(ITConsumable consumable) {
    final isLowStock = consumable.currentStock <= consumable.minimumStock;
    final stockColor = isLowStock ? Colors.red : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: stockColor,
          child: Text(
            consumable.currentStock.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          consumable.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${consumable.brand} - ${consumable.model}'),
            Text(
              'Stock: ${consumable.currentStock} ${consumable.unit} • Mínimo: ${consumable.minimumStock}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'Categoría: ${consumable.category.toUpperCase()}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            if (isLowStock)
              Text(
                'STOCK BAJO',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showConsumableDialog(consumable: consumable);
                break;
              case 'view':
                _showConsumableDetails(consumable);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility),
                  SizedBox(width: 8),
                  Text('Ver Detalles'),
                ],
              ),
            ),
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
          ],
        ),
        onTap: () => _showConsumableDetails(consumable),
      ),
    );
  }

  void _showConsumableDialog({ITConsumable? consumable}) {
    showDialog(
      context: context,
      builder: (context) => ConsumableFormDialog(consumable: consumable),
    );
  }

  void _showConsumableDetails(ITConsumable consumable) {
    showDialog(
      context: context,
      builder: (context) => ConsumableDetailsDialog(consumable: consumable),
    );
  }
}

// Consumable Form Dialog
class ConsumableFormDialog extends StatefulWidget {
  final ITConsumable? consumable;

  const ConsumableFormDialog({super.key, this.consumable});

  @override
  State<ConsumableFormDialog> createState() => _ConsumableFormDialogState();
}

class _ConsumableFormDialogState extends State<ConsumableFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _currentStockController;
  late TextEditingController _minimumStockController;
  late TextEditingController _unitController;
  late TextEditingController _unitPriceController;
  String _selectedCategory = 'otros';

  final List<String> _categories = [
    'cables',
    'conectores',
    'memoria',
    'almacenamiento',
    'tinta',
    'papel',
    'otros'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.consumable?.name ?? '');
    _descriptionController = TextEditingController(text: widget.consumable?.description ?? '');
    _brandController = TextEditingController(text: widget.consumable?.brand ?? '');
    _modelController = TextEditingController(text: widget.consumable?.model ?? '');
    _currentStockController = TextEditingController(text: widget.consumable?.currentStock.toString() ?? '0');
    _minimumStockController = TextEditingController(text: widget.consumable?.minimumStock.toString() ?? '0');
    _unitController = TextEditingController(text: widget.consumable?.unit ?? 'unidad');
    _unitPriceController = TextEditingController(text: widget.consumable?.unitPrice.toString() ?? '0.0');
    _selectedCategory = widget.consumable?.category ?? 'otros';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _currentStockController.dispose();
    _minimumStockController.dispose();
    _unitController.dispose();
    _unitPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.consumable == null ? 'Nuevo Consumible' : 'Editar Consumible'),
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
                    labelText: 'Nombre *',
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
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese la descripción';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Categoría *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedCategory,
                  items: _categories.map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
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
                            return 'Por favor ingrese la marca';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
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
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _currentStockController,
                        decoration: const InputDecoration(
                          labelText: 'Stock Actual *',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese el stock actual';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Por favor ingrese un número válido';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _minimumStockController,
                        decoration: const InputDecoration(
                          labelText: 'Stock Mínimo *',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese el stock mínimo';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Por favor ingrese un número válido';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unidad *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese la unidad';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _unitPriceController,
                        decoration: const InputDecoration(
                          labelText: 'Precio Unitario *',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese el precio';
                          }
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

                          if (double.tryParse(value) == null) {
                            return 'Por favor ingrese un número válido';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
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
          onPressed: _saveConsumable,
          child: Text(widget.consumable == null ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }

  void _saveConsumable() {
    if (_formKey.currentState!.validate()) {
      final consumable = ITConsumable(
        id: widget.consumable?.id,
        name: _nameController.text,
        description: _descriptionController.text,
        category: _selectedCategory,
        brand: _brandController.text,
        model: _modelController.text,
        currentStock: int.parse(_currentStockController.text),
        minimumStock: int.parse(_minimumStockController.text),
        unit: _unitController.text,
        unitPrice: double.parse(_unitPriceController.text),
        createdAt: widget.consumable?.createdAt,
        updatedAt: widget.consumable?.updatedAt,
      );

      if (widget.consumable == null) {
        context.read<ITProvider>().createConsumable(consumable);
      } else {
        context.read<ITProvider>().updateConsumable(widget.consumable!.id!, consumable);
      }

      Navigator.of(context).pop();
    }
  }
}

// Consumable Details Dialog
class ConsumableDetailsDialog extends StatelessWidget {
  final ITConsumable consumable;

  const ConsumableDetailsDialog({super.key, required this.consumable});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(consumable.name),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Descripción', consumable.description),
            _buildDetailRow('Categoría', consumable.category.toUpperCase()),
            _buildDetailRow('Marca', consumable.brand),
            _buildDetailRow('Modelo', consumable.model),
            _buildDetailRow('Stock Actual', '${consumable.currentStock} ${consumable.unit}'),
            _buildDetailRow('Stock Mínimo', '${consumable.minimumStock} ${consumable.unit}'),
            _buildDetailRow('Precio Unitario', '\$${consumable.unitPrice.toStringAsFixed(2)}'),
            if (consumable.location != null)
              _buildDetailRow('Ubicación', consumable.location!),
            if (consumable.createdAt != null)
              _buildDetailRow('Creado', consumable.createdAt!.toString().split('.')[0]),
            if (consumable.updatedAt != null)
              _buildDetailRow('Actualizado', consumable.updatedAt!.toString().split('.')[0]),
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
