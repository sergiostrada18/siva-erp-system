import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/hse_bloc.dart';
import '../../domain/entities/safety_incident.dart';

/// Pantalla de gestión de incidentes de seguridad
class SafetyIncidentsScreen extends StatefulWidget {
  const SafetyIncidentsScreen({Key? key}) : super(key: key);

  @override
  State<SafetyIncidentsScreen> createState() => _SafetyIncidentsScreenState();
}

class _SafetyIncidentsScreenState extends State<SafetyIncidentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadIncidents();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadIncidents() {
    context.read<HSEBloc>().add(LoadSafetyIncidents());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Incidentes de Seguridad'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todos', icon: Icon(Icons.list)),
            Tab(text: 'Abiertos', icon: Icon(Icons.error_outline)),
            Tab(text: 'En Investigación', icon: Icon(Icons.search)),
            Tab(text: 'Cerrados', icon: Icon(Icons.check_circle)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadIncidents,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildIncidentsList(null),
                _buildIncidentsList(IncidentStatus.open),
                _buildIncidentsList(IncidentStatus.investigating),
                _buildIncidentsList(IncidentStatus.closed),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewIncidentDialog,
        child: const Icon(Icons.add),
        tooltip: 'Reportar Incidente',
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Buscar incidentes...',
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
    );
  }

  Widget _buildIncidentsList(IncidentStatus? status) {
    return BlocBuilder<HSEBloc, HSEState>(
      builder: (context, state) {
        if (state is HSELoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is HSEError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'Error al cargar incidentes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadIncidents,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        // Mock data para demostración
        final incidents = _getMockIncidents();
        final filteredIncidents = incidents.where((incident) {
          final matchesStatus = status == null || incident.status == status;
          final matchesSearch = _searchController.text.isEmpty ||
              incident.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
              incident.description.toLowerCase().contains(_searchController.text.toLowerCase());
          return matchesStatus && matchesSearch;
        }).toList();

        if (filteredIncidents.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No hay incidentes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('No se encontraron incidentes con los filtros aplicados'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadIncidents(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredIncidents.length,
            itemBuilder: (context, index) {
              final incident = filteredIncidents[index];
              return _buildIncidentCard(incident);
            },
          ),
        );
      },
    );
  }

  Widget _buildIncidentCard(SafetyIncident incident) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showIncidentDetails(incident),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(incident.severity).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      incident.severity.displayName,
                      style: TextStyle(
                        color: _getSeverityColor(incident.severity),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(incident.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      incident.status.displayName,
                      style: TextStyle(
                        color: _getStatusColor(incident.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(incident.occurredAt),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                incident.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                incident.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    incident.location,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.person,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    incident.reportedBy,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (incident.injuredPersons > 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_hospital, size: 16, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        '${incident.injuredPersons} persona(s) herida(s)',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
      builder: (context) => _IncidentFilterBottomSheet(
        onFilterApplied: (filters) {
          // Implementar filtros
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showNewIncidentDialog() {
    showDialog(
      context: context,
      builder: (context) => _NewIncidentDialog(
        onIncidentCreated: (incident) {
          context.read<HSEBloc>().add(CreateSafetyIncident(incident: incident));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showIncidentDetails(SafetyIncident incident) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SafetyIncidentDetailScreen(incident: incident),
      ),
    );
  }

  Color _getSeverityColor(IncidentSeverity severity) {
    switch (severity) {
      case IncidentSeverity.low:
        return Colors.green;
      case IncidentSeverity.medium:
        return Colors.orange;
      case IncidentSeverity.high:
        return Colors.red;
      case IncidentSeverity.critical:
        return Colors.red[900]!;
    }
  }

  Color _getStatusColor(IncidentStatus status) {
    switch (status) {
      case IncidentStatus.open:
        return Colors.red;
      case IncidentStatus.investigating:
        return Colors.orange;
      case IncidentStatus.closed:
        return Colors.green;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<SafetyIncident> _getMockIncidents() {
    return [
      SafetyIncident(
        id: '1',
        title: 'Caída en escalera',
        description: 'Empleado resbaló en escalera debido a superficie húmeda',
        severity: IncidentSeverity.medium,
        status: IncidentStatus.investigating,
        location: 'Planta Principal - Área A',
        occurredAt: DateTime.now().subtract(const Duration(days: 2)),
        reportedBy: 'Juan Pérez',
        injuredPersons: 1,
        witnesses: ['María García'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      SafetyIncident(
        id: '2',
        title: 'Derrame químico menor',
        description: 'Pequeño derrame de lubricante en área de mantenimiento',
        severity: IncidentSeverity.low,
        status: IncidentStatus.closed,
        location: 'Taller de Mantenimiento',
        occurredAt: DateTime.now().subtract(const Duration(days: 5)),
        reportedBy: 'Carlos López',
        injuredPersons: 0,
        witnesses: [],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}

// Bottom sheet para filtros
class _IncidentFilterBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onFilterApplied;

  const _IncidentFilterBottomSheet({required this.onFilterApplied});

  @override
  State<_IncidentFilterBottomSheet> createState() => _IncidentFilterBottomSheetState();
}

class _IncidentFilterBottomSheetState extends State<_IncidentFilterBottomSheet> {
  IncidentSeverity? _selectedSeverity;
  IncidentStatus? _selectedStatus;
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrar Incidentes',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Severidad',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: IncidentSeverity.values.map((severity) {
              return FilterChip(
                label: Text(severity.displayName),
                selected: _selectedSeverity == severity,
                onSelected: (selected) {
                  setState(() {
                    _selectedSeverity = selected ? severity : null;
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
            children: IncidentStatus.values.map((status) {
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
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedSeverity = null;
                      _selectedStatus = null;
                      _dateRange = null;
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
                      'severity': _selectedSeverity,
                      'status': _selectedStatus,
                      'dateRange': _dateRange,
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

// Dialog para crear nuevo incidente
class _NewIncidentDialog extends StatefulWidget {
  final Function(SafetyIncident) onIncidentCreated;

  const _NewIncidentDialog({required this.onIncidentCreated});

  @override
  State<_NewIncidentDialog> createState() => _NewIncidentDialogState();
}

class _NewIncidentDialogState extends State<_NewIncidentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  IncidentSeverity _severity = IncidentSeverity.low;
  int _injuredPersons = 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reportar Incidente'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título del incidente',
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
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Este campo es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Ubicación',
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
              DropdownButtonFormField<IncidentSeverity>(
                value: _severity,
                decoration: const InputDecoration(
                  labelText: 'Severidad',
                  border: OutlineInputBorder(),
                ),
                items: IncidentSeverity.values.map((severity) {
                  return DropdownMenuItem(
                    value: severity,
                    child: Text(severity.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _severity = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _injuredPersons.toString(),
                decoration: const InputDecoration(
                  labelText: 'Personas heridas',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _injuredPersons = int.tryParse(value) ?? 0;
                },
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
              final incident = SafetyIncident(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleController.text,
                description: _descriptionController.text,
                severity: _severity,
                status: IncidentStatus.open,
                location: _locationController.text,
                occurredAt: DateTime.now(),
                reportedBy: 'Usuario Actual', // En implementación real obtener del contexto
                injuredPersons: _injuredPersons,
                witnesses: [],
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              widget.onIncidentCreated(incident);
            }
          },
          child: const Text('Reportar'),
        ),
      ],
    );
  }
}

// Pantalla de detalles del incidente (placeholder)
class SafetyIncidentDetailScreen extends StatelessWidget {
  final SafetyIncident incident;

  const SafetyIncidentDetailScreen({Key? key, required this.incident}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Incidente: ${incident.title}'),
      ),
      body: const Center(
        child: Text('Detalles del incidente'),
      ),
    );
  }
}
