// 🎫 IT Tickets Management - Gestión de Tickets IT
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../utils/constants.dart';
import '../../../../utils/storage_util.dart';

class ITTicketsPage extends StatefulWidget {
  final bool openNewForm;
  
  const ITTicketsPage({Key? key, this.openNewForm = false}) : super(key: key);

  @override
  State<ITTicketsPage> createState() => _ITTicketsPageState();
}

class _ITTicketsPageState extends State<ITTicketsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _tickets = [];
  String? _error;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadTickets();
    
    if (widget.openNewForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTicketForm();
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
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
        Uri.parse('${Constants.apiUrl}/it/tickets/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _tickets = List<Map<String, dynamic>>.from(json.decode(response.body));
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error al cargar tickets: ${response.statusCode}';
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

  List<Map<String, dynamic>> _getFilteredTickets(String status) {
    var filtered = status == 'all' 
        ? _tickets 
        : _tickets.where((ticket) => ticket['status'] == status).toList();

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((ticket) {
        final title = ticket['title']?.toString().toLowerCase() ?? '';
        final description = ticket['description']?.toString().toLowerCase() ?? '';
        final ticketNumber = ticket['ticket_number']?.toString().toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();
        
        return title.contains(query) || 
               description.contains(query) || 
               ticketNumber.contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🎫 Tickets IT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTickets,
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showTicketForm,
            tooltip: 'Nuevo Ticket',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(
              icon: const Icon(Icons.all_inbox),
              text: 'Todos (${_getFilteredTickets('all').length})',
            ),
            Tab(
              icon: const Icon(Icons.pending),
              text: 'Abiertos (${_getFilteredTickets('open').length})',
            ),
            Tab(
              icon: const Icon(Icons.work),
              text: 'En Proceso (${_getFilteredTickets('in_progress').length})',
            ),
            Tab(
              icon: const Icon(Icons.check_circle),
              text: 'Cerrados (${_getFilteredTickets('closed').length})',
            ),
          ],
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : Column(
                  children: [
                    _buildSearchBar(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTicketsList('all'),
                          _buildTicketsList('open'),
                          _buildTicketsList('in_progress'),
                          _buildTicketsList('closed'),
                        ],
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showTicketForm,
        child: const Icon(Icons.add),
        tooltip: 'Nuevo Ticket',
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
            'Error al cargar tickets',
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
            onPressed: _loadTickets,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Buscar tickets (título, descripción, número)...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildTicketsList(String filterStatus) {
    final filteredTickets = _getFilteredTickets(filterStatus);

    if (filteredTickets.isEmpty) {
      return _buildEmptyState(filterStatus);
    }

    return RefreshIndicator(
      onRefresh: _loadTickets,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filteredTickets.length,
        itemBuilder: (context, index) {
          final ticket = filteredTickets[index];
          return _buildTicketCard(ticket);
        },
      ),
    );
  }

  Widget _buildTicketCard(Map<String, dynamic> ticket) {
    final status = ticket['status'] ?? 'open';
    final priority = ticket['priority'] ?? 'medium';
    final type = ticket['type'] ?? 'incident';
    final statusColor = _getStatusColor(status);
    final priorityColor = _getPriorityColor(priority);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _showTicketDetails(ticket),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con número de ticket y estado
              Row(
                children: [
                  Icon(
                    _getTypeIcon(type),
                    size: 20,
                    color: _getTypeColor(type),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    ticket['ticket_number'] ?? 'T-000',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getStatusText(status),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Título del ticket
              Text(
                ticket['title'] ?? 'Sin título',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Descripción (primeras líneas)
              if (ticket['description'] != null && ticket['description'].isNotEmpty)
                Text(
                  ticket['description'],
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              // Información adicional
              Row(
                children: [
                  // Prioridad
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: priorityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.flag,
                          size: 12,
                          color: priorityColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getPriorityText(priority),
                          style: TextStyle(
                            color: priorityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tipo
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _getTypeText(type),
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Fecha de creación
                  Text(
                    _formatDate(ticket['created_at']),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              // Asignado a (si aplica)
              if (ticket['assigned_to_name'] != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Asignado a: ${ticket['assigned_to_name']}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
              // Acciones
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (status != 'closed')
                    TextButton.icon(
                      onPressed: () => _updateTicketStatus(ticket, 'in_progress'),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: const Text('Procesar'),
                      style: TextButton.styleFrom(foregroundColor: Colors.blue),
                    ),
                  if (status == 'in_progress')
                    TextButton.icon(
                      onPressed: () => _updateTicketStatus(ticket, 'closed'),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Cerrar'),
                      style: TextButton.styleFrom(foregroundColor: Colors.green),
                    ),
                  TextButton.icon(
                    onPressed: () => _showTicketForm(ticket: ticket),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Editar'),
                    style: TextButton.styleFrom(foregroundColor: Colors.orange),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String filterStatus) {
    String message;
    String description;
    
    switch (filterStatus) {
      case 'open':
        message = 'No hay tickets abiertos';
        description = 'Todos los tickets han sido procesados o cerrados';
        break;
      case 'in_progress':
        message = 'No hay tickets en proceso';
        description = 'No hay tickets siendo trabajados actualmente';
        break;
      case 'closed':
        message = 'No hay tickets cerrados';
        description = 'No se han cerrado tickets aún';
        break;
      default:
        message = _searchQuery.isEmpty ? 'No hay tickets registrados' : 'No se encontraron tickets';
        description = _searchQuery.isEmpty 
            ? 'Comienza creando tu primer ticket de soporte'
            : 'Intenta con otros términos de búsqueda';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.support_agent,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isEmpty && filterStatus == 'all') ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _showTicketForm,
              icon: const Icon(Icons.add),
              label: const Text('Crear Ticket'),
            ),
          ],
        ],
      ),
    );
  }

  // Métodos de utilidad
  Color _getStatusColor(String status) {
    switch (status) {
      case 'open': return Colors.orange;
      case 'in_progress': return Colors.blue;
      case 'closed': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'open': return 'Abierto';
      case 'in_progress': return 'En Proceso';
      case 'closed': return 'Cerrado';
      default: return 'Desconocido';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'low': return Colors.green;
      case 'medium': return Colors.orange;
      case 'high': return Colors.red;
      case 'critical': return Colors.purple;
      default: return Colors.grey;
    }
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case 'low': return 'Baja';
      case 'medium': return 'Media';
      case 'high': return 'Alta';
      case 'critical': return 'Crítica';
      default: return 'Desconocida';
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'incident': return Icons.error;
      case 'request': return Icons.request_page;
      case 'change': return Icons.change_circle;
      case 'problem': return Icons.bug_report;
      default: return Icons.help;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'incident': return Colors.red;
      case 'request': return Colors.blue;
      case 'change': return Colors.purple;
      case 'problem': return Colors.orange;
      default: return Colors.grey;
    }
  }

  String _getTypeText(String type) {
    switch (type) {
      case 'incident': return 'Incidencia';
      case 'request': return 'Requerimiento';
      case 'change': return 'Cambio';
      case 'problem': return 'Problema';
      default: return 'Otros';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  // Métodos de navegación y acciones
  void _showTicketDetails(Map<String, dynamic> ticket) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ticket ${ticket['ticket_number'] ?? ''}'),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Título', ticket['title'] ?? 'N/A'),
                _buildDetailRow('Estado', _getStatusText(ticket['status'] ?? 'open')),
                _buildDetailRow('Prioridad', _getPriorityText(ticket['priority'] ?? 'medium')),
                _buildDetailRow('Tipo', _getTypeText(ticket['type'] ?? 'incident')),
                _buildDetailRow('Creado por', ticket['created_by_name'] ?? 'N/A'),
                _buildDetailRow('Asignado a', ticket['assigned_to_name'] ?? 'No asignado'),
                _buildDetailRow('Fecha de creación', _formatDate(ticket['created_at'])),
                if (ticket['updated_at'] != null)
                  _buildDetailRow('Última actualización', _formatDate(ticket['updated_at'])),
                const SizedBox(height: 12),
                const Text(
                  'Descripción:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(ticket['description'] ?? 'Sin descripción'),
                if (ticket['resolution'] != null && ticket['resolution'].isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Resolución:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(ticket['resolution']),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          if (ticket['status'] != 'closed')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showTicketForm(ticket: ticket);
              },
              child: const Text('Editar'),
            ),
        ],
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

  void _showTicketForm({Map<String, dynamic>? ticket}) {
    showDialog(
      context: context,
      builder: (context) => TicketFormDialog(
        ticket: ticket,
        onSaved: () {
          _loadTickets();
        },
      ),
    );
  }

  Future<void> _updateTicketStatus(Map<String, dynamic> ticket, String newStatus) async {
    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'status': newStatus,
      });

      final response = await http.patch(
        Uri.parse('${Constants.apiUrl}/it/tickets/${ticket['id']}/status'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Estado actualizado a ${_getStatusText(newStatus)}'),
            backgroundColor: Colors.green,
          ),
        );
        _loadTickets();
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al actualizar estado: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// Diálogo de formulario de ticket
class TicketFormDialog extends StatefulWidget {
  final Map<String, dynamic>? ticket;
  final VoidCallback onSaved;

  const TicketFormDialog({
    Key? key,
    this.ticket,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<TicketFormDialog> createState() => _TicketFormDialogState();
}

class _TicketFormDialogState extends State<TicketFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _resolutionController;
  
  String _selectedPriority = 'medium';
  String _selectedType = 'incident';
  String _selectedStatus = 'open';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.ticket?['title'] ?? '');
    _descriptionController = TextEditingController(text: widget.ticket?['description'] ?? '');
    _resolutionController = TextEditingController(text: widget.ticket?['resolution'] ?? '');
    
    _selectedPriority = widget.ticket?['priority'] ?? 'medium';
    _selectedType = widget.ticket?['type'] ?? 'incident';
    _selectedStatus = widget.ticket?['status'] ?? 'open';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _resolutionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.ticket == null ? 'Nuevo Ticket IT' : 'Editar Ticket IT'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título del ticket *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'El título es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Tipo *',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'incident', child: Text('Incidencia')),
                          DropdownMenuItem(value: 'request', child: Text('Requerimiento')),
                          DropdownMenuItem(value: 'change', child: Text('Cambio')),
                          DropdownMenuItem(value: 'problem', child: Text('Problema')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Prioridad *',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'low', child: Text('Baja')),
                          DropdownMenuItem(value: 'medium', child: Text('Media')),
                          DropdownMenuItem(value: 'high', child: Text('Alta')),
                          DropdownMenuItem(value: 'critical', child: Text('Crítica')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedPriority = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                if (widget.ticket != null) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'open', child: Text('Abierto')),
                      DropdownMenuItem(value: 'in_progress', child: Text('En Proceso')),
                      DropdownMenuItem(value: 'closed', child: Text('Cerrado')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción *',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'La descripción es requerida';
                    }
                    return null;
                  },
                ),
                if (widget.ticket != null) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _resolutionController,
                    decoration: const InputDecoration(
                      labelText: 'Resolución',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveTicket,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.ticket == null ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }

  Future<void> _saveTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final body = json.encode({
        'title': _titleController.text,
        'description': _descriptionController.text,
        'type': _selectedType,
        'priority': _selectedPriority,
        if (widget.ticket != null) 'status': _selectedStatus,
        if (_resolutionController.text.isNotEmpty) 'resolution': _resolutionController.text,
      });

      final response = widget.ticket == null
          ? await http.post(
              Uri.parse('${Constants.apiUrl}/it/tickets/'),
              headers: headers,
              body: body,
            )
          : await http.put(
              Uri.parse('${Constants.apiUrl}/it/tickets/${widget.ticket!['id']}'),
              headers: headers,
              body: body,
            );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context);
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.ticket == null 
                ? '✅ Ticket creado correctamente' 
                : '✅ Ticket actualizado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al guardar ticket: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
