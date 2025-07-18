import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee.dart';
import '../models/asset.dart';
import '../providers/employee_provider.dart';
import '../providers/asset_provider.dart';
import '../providers/custody_provider.dart';

class CustodyAssignmentScreen extends StatefulWidget {
  const CustodyAssignmentScreen({super.key});

  @override
  State<CustodyAssignmentScreen> createState() => _CustodyAssignmentScreenState();
}

class _CustodyAssignmentScreenState extends State<CustodyAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  Employee? _selectedEmployee;
  final List<Asset> _selectedAssets = [];
  List<Asset> _availableAssets = [];
  String _custodyType = 'asignacion';
  DateTime? _expectedReturnDate;
  final _conditionController = TextEditingController();
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();
  
  bool _isLoading = false;
  String _assetFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final assetProvider = Provider.of<AssetProvider>(context, listen: false);
      
      await Future.wait([
        employeeProvider.fetchEmployees(),
        assetProvider.fetchAssets(),
      ]);
      
      _updateAvailableAssets();
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateAvailableAssets() {
    final assetProvider = Provider.of<AssetProvider>(context, listen: false);
    final allAssets = assetProvider.assets;
    
    setState(() {
      _availableAssets = allAssets.where((asset) {
        // Filtrar por disponibilidad
        bool isAvailable = asset.status == 'disponible';
        
        // Filtrar por tipo si se seleccionó uno específico
        if (_assetFilter != 'all') {
          isAvailable = isAvailable && asset.assetType == _assetFilter;
        }
        
        // Filtrar por búsqueda
        if (_searchController.text.isNotEmpty) {
          String search = _searchController.text.toLowerCase();
          isAvailable = isAvailable && (
            asset.name.toLowerCase().contains(search) ||
            asset.assetCode.toLowerCase().contains(search) ||
            (asset.description?.toLowerCase().contains(search) ?? false)
          );
        }
        
        return isAvailable;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Resguardo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando datos...'),
                ],
              ),
            )
          : Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEmployeeSelection(),
                    const SizedBox(height: 24),
                    _buildCustodyTypeSelection(),
                    const SizedBox(height: 24),
                    _buildAssetSelection(),
                    const SizedBox(height: 24),
                    _buildAdditionalInfo(),
                  ],
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seleccionar Empleado',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Consumer<EmployeeProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                return DropdownButtonFormField<Employee>(
                  value: _selectedEmployee,
                  decoration: const InputDecoration(
                    labelText: 'Empleado',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  items: provider.employees.map((employee) {
                    return DropdownMenuItem<Employee>(
                      value: employee,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              employee.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            Text(
                              '${employee.department} - ${employee.position}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (employee) {
                    setState(() {
                      _selectedEmployee = employee;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Por favor seleccione un empleado';
                    }
                    return null;
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustodyTypeSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tipo de Resguardo',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _custodyType,
              decoration: const InputDecoration(
                labelText: 'Tipo',
                prefixIcon: Icon(Icons.assignment),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'asignacion', child: Text('Asignación')),
                DropdownMenuItem(value: 'prestamo_temporal', child: Text('Préstamo Temporal')),
                DropdownMenuItem(value: 'asignacion_permanente', child: Text('Asignación Permanente')),
              ],
              onChanged: (value) {
                setState(() {
                  _custodyType = value!;
                });
              },
            ),
            if (_custodyType == 'prestamo_temporal') ...[
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 7)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      _expectedReturnDate = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha esperada de devolución',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _expectedReturnDate != null
                        ? '${_expectedReturnDate!.day}/${_expectedReturnDate!.month}/${_expectedReturnDate!.year}'
                        : 'Seleccionar fecha',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssetSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Seleccionar Activos',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    await _refreshAssets();
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Actualizar lista de activos',
                ),
                Chip(
                  label: Text('${_selectedAssets.length} seleccionados'),
                  backgroundColor: Colors.blue.shade100,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Filtros
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar activos...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => _updateAvailableAssets(),
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _assetFilter,
                  onChanged: (value) {
                    setState(() {
                      _assetFilter = value!;
                    });
                    _updateAvailableAssets();
                  },
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'herramienta', child: Text('Herramientas')),
                    DropdownMenuItem(value: 'equipo', child: Text('Equipos')),
                    DropdownMenuItem(value: 'vehiculo', child: Text('Vehículos')),
                    DropdownMenuItem(value: 'equipo_computo', child: Text('Cómputo')),
                    DropdownMenuItem(value: 'mobiliario', child: Text('Mobiliario')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Lista de activos disponibles
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                itemCount: _availableAssets.length,
                itemBuilder: (context, index) {
                  final asset = _availableAssets[index];
                  final isSelected = _selectedAssets.contains(asset);
                  
                  return ListTile(
                    leading: Checkbox(
                      value: isSelected,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedAssets.add(asset);
                          } else {
                            _selectedAssets.remove(asset);
                          }
                        });
                      },
                    ),
                    title: Text(asset.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Código: ${asset.assetCode}'),
                        Text('Tipo: ${asset.assetType}'),
                        if (asset.description != null)
                          Text(asset.description!, 
                            style: TextStyle(color: Colors.grey[600]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: Icon(
                      _getAssetTypeIcon(asset.assetType),
                      color: Colors.grey[600],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Adicional',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _conditionController,
              decoration: const InputDecoration(
                labelText: 'Condición de los activos',
                prefixIcon: Icon(Icons.info_outline),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas adicionales',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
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
              onPressed: _selectedAssets.isNotEmpty && _selectedEmployee != null
                  ? _createCustody
                  : null,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear Resguardo'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAssetTypeIcon(String assetType) {
    switch (assetType) {
      case 'herramienta':
        return Icons.build;
      case 'equipo':
        return Icons.precision_manufacturing;
      case 'vehiculo':
        return Icons.directions_car;
      case 'equipo_computo':
        return Icons.computer;
      case 'mobiliario':
        return Icons.chair;
      default:
        return Icons.inventory_2;
    }
  }

  Future<void> _createCustody() async {
    if (!_formKey.currentState!.validate() || _selectedAssets.isEmpty || _selectedEmployee == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
      
      final success = await custodyProvider.createCustody(
        employeeId: _selectedEmployee!.employeeId,
        assetCodes: _selectedAssets.map((asset) => asset.assetCode).toList(),
        custodyType: _custodyType,
        expectedReturnDate: _expectedReturnDate,
        assignmentCondition: _conditionController.text.isEmpty ? null : _conditionController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resguardo creado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al crear resguardo: ${custodyProvider.error ?? "Error desconocido"}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear resguardo: $e'),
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

  Future<void> _refreshAssets() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final assetProvider = Provider.of<AssetProvider>(context, listen: false);
      await assetProvider.fetchAssets();
      
      _updateAvailableAssets();
      
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lista de activos actualizada'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error refreshing assets: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar activos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _conditionController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
