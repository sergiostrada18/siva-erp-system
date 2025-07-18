// 🔧 IT Maintenance Management - Gestión de Mantenimientos IT
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../utils/constants.dart';
import '../../../../utils/storage_util.dart';

class ITMaintenancePage extends StatefulWidget {
  const ITMaintenancePage({Key? key}) : super(key: key);

  @override
  State<ITMaintenancePage> createState() => _ITMaintenancePageState();
}

class _ITMaintenancePageState extends State<ITMaintenancePage> with TickerProviderStateMixin {
  bool _isLoading = true;
  List<dynamic> _maintenances = [];
  List<dynamic> _assets = [];
  String? _error;
  late TabController _tabController;
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadMaintenances(),
      _loadAssets(),
    ]);
  }

  Future<void> _loadMaintenances() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/it/maintenance/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _maintenances = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error al cargar mantenimientos: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAssets() async {
    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/it/assets/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _assets = json.decode(response.body);
        });
      }
    } catch (e) {
      print('Error al cargar activos: $e');
    }
  }

  Future<void> _createMaintenance() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => _MaintenanceFormDialog(assets: _assets),
    );
    
    if (result == true) {
      _loadMaintenances();
    }
  }

  List<dynamic> get _filteredMaintenances {
    if (_searchQuery.isEmpty) return _maintenances;
    return _maintenances.where((maintenance) {
      final title = maintenance['title']?.toString().toLowerCase() ?? '';
      final description = maintenance['description']?.toString().toLowerCase() ?? '';
      final assetName = maintenance['asset_name']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      
      return title.contains(query) || 
             description.contains(query) || 
             assetName.contains(query);
    }).toList();
  }

  List<dynamic> _getMaintenancesByStatus(String status) {
    return _filteredMaintenances.where((maintenance) => maintenance['status'] == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🔧 Gestión de Mantenimientos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Actualizar',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Barra de búsqueda
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar mantenimientos...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              // Tabs
              TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'Pendientes (${_getMaintenancesByStatus('pending').length})'),
                  Tab(text: 'En Progreso (${_getMaintenancesByStatus('in_progress').length})'),
                  Tab(text: 'Completados (${_getMaintenancesByStatus('completed').length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMaintenancesList(_getMaintenancesByStatus('pending')),
                    _buildMaintenancesList(_getMaintenancesByStatus('in_progress')),
                    _buildMaintenancesList(_getMaintenancesByStatus('completed')),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createMaintenance,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Mantenimiento'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar mantenimientos',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenancesList(List<dynamic> maintenances) {
    if (maintenances.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.build_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay mantenimientos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Los mantenimientos aparecerán aquí cuando se programen',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: maintenances.length,
        itemBuilder: (context, index) {
          final maintenance = maintenances[index];
          return _buildMaintenanceCard(maintenance);
        },
      ),
    );
  }

  Widget _buildMaintenanceCard(Map<String, dynamic> maintenance) {
    final status = maintenance['status'] ?? 'pending';
    final priority = maintenance['priority'] ?? 'medium';
    
    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case 'in_progress':
        statusColor = Colors.blue;
        statusIcon = Icons.build;
        break;
      case 'completed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    Color priorityColor;
    switch (priority) {
      case 'high':
        priorityColor = Colors.red;
        break;
      case 'medium':
        priorityColor = Colors.orange;
        break;
      case 'low':
        priorityColor = Colors.green;
        break;
      default:
        priorityColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _viewMaintenanceDetails(maintenance),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header del mantenimiento
              Row(
                children: [
                  Expanded(
                    child: Text(
                      maintenance['title'] ?? 'Sin título',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: priorityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: priorityColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      priority.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: priorityColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Activo
              if (maintenance['asset_name'] != null)
                Row(
                  children: [
                    Icon(Icons.computer, size: 16, color: Theme.of(context).colorScheme.outline),
                    const SizedBox(width: 4),
                    Text(
                      'Activo: ${maintenance['asset_name']}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              
              // Descripción
              if (maintenance['description'] != null)
                Text(
                  maintenance['description'],
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              
              // Footer del mantenimiento
              Row(
                children: [
                  // Estado
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          _getStatusLabel(status),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  
                  // Fecha programada
                  if (maintenance['scheduled_date'] != null)
                    Text(
                      'Programado: ${_formatDate(maintenance['scheduled_date'])}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'PENDIENTE';
      case 'in_progress':
        return 'EN PROGRESO';
      case 'completed':
        return 'COMPLETADO';
      default:
        return status.toUpperCase();
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Sin fecha';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  void _viewMaintenanceDetails(Map<String, dynamic> maintenance) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _MaintenanceDetailsPage(maintenance: maintenance),
      ),
    ).then((_) => _loadMaintenances());
  }
}

// Dialog para crear nuevo mantenimiento
class _MaintenanceFormDialog extends StatefulWidget {
  final List<dynamic> assets;

  const _MaintenanceFormDialog({required this.assets});

  @override
  State<_MaintenanceFormDialog> createState() => _MaintenanceFormDialogState();
}

class _MaintenanceFormDialogState extends State<_MaintenanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _selectedAssetId;
  String _priority = 'medium';
  String _type = 'preventive';
  DateTime? _scheduledDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() => _scheduledDate = date);
    }
  }

  Future<void> _submitMaintenance() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'asset_id': int.tryParse(_selectedAssetId ?? ''),
        'priority': _priority,
        'type': _type,
        'status': 'pending',
        'scheduled_date': _scheduledDate?.toIso8601String(),
      });

      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/it/maintenance/'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 201) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mantenimiento programado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Error al programar mantenimiento: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Mantenimiento'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Título
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return 'El título es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Activo
                DropdownButtonFormField<String>(
                  value: _selectedAssetId,
                  decoration: const InputDecoration(
                    labelText: 'Activo *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null) {
                      return 'Selecciona un activo';
                    }
                    return null;
                  },
                  items: widget.assets.map((asset) => 
                    DropdownMenuItem(
                      value: asset['id'].toString(),
                      child: Text(asset['name'] ?? 'Sin nombre'),
                    )
                  ).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAssetId = value);
                  },
                ),
                const SizedBox(height: 16),

                // Tipo y Prioridad
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _type,
                        decoration: const InputDecoration(
                          labelText: 'Tipo',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'preventive', child: Text('Preventivo')),
                          DropdownMenuItem(value: 'corrective', child: Text('Correctivo')),
                          DropdownMenuItem(value: 'predictive', child: Text('Predictivo')),
                        ],
                        onChanged: (value) {
                          setState(() => _type = value!);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _priority,
                        decoration: const InputDecoration(
                          labelText: 'Prioridad',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'low', child: Text('Baja')),
                          DropdownMenuItem(value: 'medium', child: Text('Media')),
                          DropdownMenuItem(value: 'high', child: Text('Alta')),
                        ],
                        onChanged: (value) {
                          setState(() => _priority = value!);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Fecha programada
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha Programada',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _scheduledDate != null
                          ? '${_scheduledDate!.day}/${_scheduledDate!.month}/${_scheduledDate!.year}'
                          : 'Seleccionar fecha',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Descripción
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return 'La descripción es requerida';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitMaintenance,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Programar'),
        ),
      ],
    );
  }
}

// Página de detalles del mantenimiento
class _MaintenanceDetailsPage extends StatefulWidget {
  final Map<String, dynamic> maintenance;

  const _MaintenanceDetailsPage({required this.maintenance});

  @override
  State<_MaintenanceDetailsPage> createState() => _MaintenanceDetailsPageState();
}

class _MaintenanceDetailsPageState extends State<_MaintenanceDetailsPage> {
  late Map<String, dynamic> _maintenance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _maintenance = Map.from(widget.maintenance);
  }

  Future<void> _updateMaintenanceStatus(String newStatus) async {
    setState(() => _isLoading = true);

    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final body = json.encode({'status': newStatus});

      final response = await http.put(
        Uri.parse('${Constants.apiUrl}/it/maintenance/${_maintenance['id']}/'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        setState(() {
          _maintenance['status'] = newStatus;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Estado actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Error al actualizar estado: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mantenimiento #${_maintenance['id']}'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _updateMaintenanceStatus,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'pending', child: Text('Marcar como Pendiente')),
              const PopupMenuItem(value: 'in_progress', child: Text('Iniciar')),
              const PopupMenuItem(value: 'completed', child: Text('Completar')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    _maintenance['title'] ?? 'Sin título',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Estado actual
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Estado: ${_maintenance['status']?.toString().toUpperCase() ?? 'DESCONOCIDO'}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Descripción
                  Text(
                    'Descripción',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _maintenance['description'] ?? 'Sin descripción',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),

                  // Detalles
                  Text(
                    'Detalles',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildDetailRow('Activo', _maintenance['asset_name'] ?? 'No especificado'),
                          _buildDetailRow('Tipo', _maintenance['type'] ?? 'No especificado'),
                          _buildDetailRow('Prioridad', _maintenance['priority'] ?? 'No especificada'),
                          _buildDetailRow('Fecha programada', _formatDate(_maintenance['scheduled_date'])),
                          _buildDetailRow('Fecha de creación', _formatDate(_maintenance['created_at'])),
                          if (_maintenance['completed_at'] != null)
                            _buildDetailRow('Fecha de finalización', _formatDate(_maintenance['completed_at'])),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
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

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Sin fecha';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }
}
