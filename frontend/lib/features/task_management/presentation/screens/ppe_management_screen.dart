import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modelo simple para EPP (Equipo de Protección Personal)
class PPEEquipment {
  final String id;
  final String name;
  final String category;
  final PPEStatus status;
  final DateTime issuedDate;
  final DateTime? expiryDate;
  final String assignedTo;
  final String? serialNumber;
  final String? notes;

  PPEEquipment({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.issuedDate,
    this.expiryDate,
    required this.assignedTo,
    this.serialNumber,
    this.notes,
  });
}

enum PPEStatus {
  active,
  expired,
  damaged,
  returned,
}

extension PPEStatusExtension on PPEStatus {
  String get displayName {
    switch (this) {
      case PPEStatus.active:
        return 'Activo';
      case PPEStatus.expired:
        return 'Vencido';
      case PPEStatus.damaged:
        return 'Dañado';
      case PPEStatus.returned:
        return 'Devuelto';
    }
  }
}

/// Pantalla de gestión de EPP (Equipo de Protección Personal)
class PPEManagementScreen extends StatefulWidget {
  const PPEManagementScreen({Key? key}) : super(key: key);

  @override
  State<PPEManagementScreen> createState() => _PPEManagementScreenState();
}

class _PPEManagementScreenState extends State<PPEManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _selectedCategory = 'Todos';

  final List<String> _categories = [
    'Todos',
    'Casco',
    'Guantes',
    'Botas',
    'Chaleco',
    'Gafas',
    'Respirador',
    'Arnés',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de EPP'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todos', icon: Icon(Icons.list)),
            Tab(text: 'Activos', icon: Icon(Icons.check_circle)),
            Tab(text: 'Vencidos', icon: Icon(Icons.warning)),
            Tab(text: 'Dañados', icon: Icon(Icons.error)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPPEList(null),
                _buildPPEList(PPEStatus.active),
                _buildPPEList(PPEStatus.expired),
                _buildPPEList(PPEStatus.damaged),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAssignPPEDialog,
        child: const Icon(Icons.add),
        tooltip: 'Asignar EPP',
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar EPP o empleado...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPPEList(PPEStatus? status) {
    final equipment = _getMockPPEData();
    final filteredEquipment = equipment.where((ppe) {
      final matchesStatus = status == null || ppe.status == status;
      final matchesCategory = _selectedCategory == 'Todos' || ppe.category == _selectedCategory;
      final matchesSearch = _searchController.text.isEmpty ||
          ppe.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          ppe.assignedTo.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesStatus && matchesCategory && matchesSearch;
    }).toList();

    if (filteredEquipment.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.security,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No hay EPP',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('No se encontró equipo con los filtros aplicados'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredEquipment.length,
        itemBuilder: (context, index) {
          final ppe = filteredEquipment[index];
          return _buildPPECard(ppe);
        },
      ),
    );
  }

  Widget _buildPPECard(PPEEquipment ppe) {
    final isExpired = ppe.expiryDate != null && ppe.expiryDate!.isBefore(DateTime.now());
    final isExpiringSoon = ppe.expiryDate != null && 
                          ppe.expiryDate!.isAfter(DateTime.now()) &&
                          ppe.expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showPPEDetails(ppe),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getStatusColor(ppe.status).withOpacity(0.2),
                    child: Icon(
                      _getPPEIcon(ppe.category),
                      color: _getStatusColor(ppe.status),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ppe.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          ppe.category,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(ppe.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ppe.status.displayName,
                      style: TextStyle(
                        color: _getStatusColor(ppe.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Asignado a: ${ppe.assignedTo}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (ppe.serialNumber != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.qr_code,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'S/N: ${ppe.serialNumber}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Emitido: ${_formatDate(ppe.issuedDate)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  if (ppe.expiryDate != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.event,
                      size: 16,
                      color: isExpired ? Colors.red : (isExpiringSoon ? Colors.orange : Colors.grey[600]),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Vence: ${_formatDate(ppe.expiryDate!)}',
                      style: TextStyle(
                        color: isExpired ? Colors.red : (isExpiringSoon ? Colors.orange : Colors.grey[600]),
                        fontSize: 12,
                        fontWeight: (isExpired || isExpiringSoon) ? FontWeight.bold : null,
                      ),
                    ),
                  ],
                ],
              ),
              if (isExpired || isExpiringSoon) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isExpired ? Colors.red : Colors.orange).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning,
                        size: 16,
                        color: isExpired ? Colors.red : Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isExpired ? 'VENCIDO' : 'PRÓXIMO A VENCER',
                        style: TextStyle(
                          color: isExpired ? Colors.red : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _PPEFilterBottomSheet(
        categories: _categories,
        onFilterApplied: (filters) {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showAssignPPEDialog() {
    showDialog(
      context: context,
      builder: (context) => _AssignPPEDialog(
        onPPEAssigned: (ppe) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('EPP asignado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showPPEDetails(PPEEquipment ppe) {
    showDialog(
      context: context,
      builder: (context) => _PPEDetailDialog(ppe: ppe),
    );
  }

  Color _getStatusColor(PPEStatus status) {
    switch (status) {
      case PPEStatus.active:
        return Colors.green;
      case PPEStatus.expired:
        return Colors.red;
      case PPEStatus.damaged:
        return Colors.orange;
      case PPEStatus.returned:
        return Colors.grey;
    }
  }

  IconData _getPPEIcon(String category) {
    switch (category.toLowerCase()) {
      case 'casco':
        return Icons.construction;
      case 'guantes':
        return Icons.back_hand;
      case 'botas':
        return Icons.hiking;
      case 'chaleco':
        return Icons.safety_divider;
      case 'gafas':
        return Icons.remove_red_eye;
      case 'respirador':
        return Icons.masks;
      case 'arnés':
        return Icons.security;
      default:
        return Icons.security;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<PPEEquipment> _getMockPPEData() {
    return [
      PPEEquipment(
        id: '1',
        name: 'Casco de Seguridad 3M',
        category: 'Casco',
        status: PPEStatus.active,
        issuedDate: DateTime.now().subtract(const Duration(days: 30)),
        expiryDate: DateTime.now().add(const Duration(days: 365)),
        assignedTo: 'Juan Pérez',
        serialNumber: 'CS-001-2024',
      ),
      PPEEquipment(
        id: '2',
        name: 'Guantes Dieléctricos',
        category: 'Guantes',
        status: PPEStatus.expired,
        issuedDate: DateTime.now().subtract(const Duration(days: 200)),
        expiryDate: DateTime.now().subtract(const Duration(days: 10)),
        assignedTo: 'María García',
        serialNumber: 'GD-002-2023',
      ),
      PPEEquipment(
        id: '3',
        name: 'Botas de Seguridad',
        category: 'Botas',
        status: PPEStatus.active,
        issuedDate: DateTime.now().subtract(const Duration(days: 60)),
        expiryDate: DateTime.now().add(const Duration(days: 15)),
        assignedTo: 'Carlos López',
        serialNumber: 'BS-003-2024',
      ),
    ];
  }
}

// Bottom sheet para filtros
class _PPEFilterBottomSheet extends StatefulWidget {
  final List<String> categories;
  final Function(Map<String, dynamic>) onFilterApplied;

  const _PPEFilterBottomSheet({
    required this.categories,
    required this.onFilterApplied,
  });

  @override
  State<_PPEFilterBottomSheet> createState() => _PPEFilterBottomSheetState();
}

class _PPEFilterBottomSheetState extends State<_PPEFilterBottomSheet> {
  String? _selectedCategory;
  PPEStatus? _selectedStatus;
  bool _showExpiringSoon = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrar EPP',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Categoría',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.categories.skip(1).map((category) {
              return FilterChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? category : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Estado',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: PPEStatus.values.map((status) {
              return FilterChip(
                label: Text(status.displayName),
                selected: _selectedStatus == status,
                onSelected: (selected) {
                  setState(() {
                    _selectedStatus = selected ? status : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Próximos a vencer'),
            value: _showExpiringSoon,
            onChanged: (value) {
              setState(() {
                _showExpiringSoon = value ?? false;
              });
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = null;
                      _selectedStatus = null;
                      _showExpiringSoon = false;
                    });
                  },
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onFilterApplied({
                      'category': _selectedCategory,
                      'status': _selectedStatus,
                      'expiringSoon': _showExpiringSoon,
                    });
                  },
                  child: const Text('Aplicar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Dialog para asignar nuevo EPP
class _AssignPPEDialog extends StatefulWidget {
  final Function(PPEEquipment) onPPEAssigned;

  const _AssignPPEDialog({required this.onPPEAssigned});

  @override
  State<_AssignPPEDialog> createState() => _AssignPPEDialogState();
}

class _AssignPPEDialogState extends State<_AssignPPEDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _assignedToController = TextEditingController();
  final _serialNumberController = TextEditingController();
  String _selectedCategory = 'Casco';
  DateTime? _expiryDate;

  final List<String> _categories = [
    'Casco',
    'Guantes',
    'Botas',
    'Chaleco',
    'Gafas',
    'Respirador',
    'Arnés',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Asignar EPP'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del EPP',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _assignedToController,
                decoration: const InputDecoration(
                  labelText: 'Asignado a',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _serialNumberController,
                decoration: const InputDecoration(
                  labelText: 'Número de serie (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 365)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (date != null) {
                    setState(() => _expiryDate = date);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 8),
                      Text(
                        _expiryDate != null
                            ? 'Vencimiento: ${_formatDate(_expiryDate!)}'
                            : 'Seleccionar fecha de vencimiento',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final ppe = PPEEquipment(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: _nameController.text,
                category: _selectedCategory,
                status: PPEStatus.active,
                issuedDate: DateTime.now(),
                expiryDate: _expiryDate,
                assignedTo: _assignedToController.text,
                serialNumber: _serialNumberController.text.isNotEmpty
                    ? _serialNumberController.text
                    : null,
              );
              widget.onPPEAssigned(ppe);
            }
          },
          child: const Text('Asignar'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Dialog para detalles del EPP
class _PPEDetailDialog extends StatelessWidget {
  final PPEEquipment ppe;

  const _PPEDetailDialog({required this.ppe});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(ppe.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Categoría:', ppe.category),
          _buildDetailRow('Estado:', ppe.status.displayName),
          _buildDetailRow('Asignado a:', ppe.assignedTo),
          if (ppe.serialNumber != null)
            _buildDetailRow('Número de serie:', ppe.serialNumber!),
          _buildDetailRow('Fecha de emisión:', _formatDate(ppe.issuedDate)),
          if (ppe.expiryDate != null)
            _buildDetailRow('Fecha de vencimiento:', _formatDate(ppe.expiryDate!)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            // Aquí se implementaría la funcionalidad de edición
          },
          child: const Text('Editar'),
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
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
