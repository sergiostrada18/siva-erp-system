import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/it_ticket.dart';
import '../providers/it_provider.dart';

class ITTicketsScreen extends StatefulWidget {
  const ITTicketsScreen({super.key});

  @override
  State<ITTicketsScreen> createState() => _ITTicketsScreenState();
}

class _ITTicketsScreenState extends State<ITTicketsScreen> {
  String _searchQuery = '';
  String? _selectedType;
  String? _selectedStatus;

  final List<String> _ticketTypes = [
    'incidente',
    'solicitud',
    'problema',
    'cambio'
  ];

  final List<String> _ticketStatuses = [
    'abierto',
    'en_progreso',
    'resuelto',
    'cerrado',
    'cancelado'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ITProvider>().loadTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.support_agent,
                    color: Color(0xFF3B82F6),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tickets de TI',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestión de solicitudes y incidentes técnicos',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showTicketDialog(),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Nuevo Ticket'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => context.read<ITProvider>().loadTickets(),
                ),
              ],
            ),
          ),
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar tickets...',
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
                          ..._ticketTypes.map((type) => DropdownMenuItem(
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
                          ..._ticketStatuses.map((status) => DropdownMenuItem(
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

          // Tickets list
          Expanded(
            child: Consumer<ITProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingTickets) {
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
                          'Error al cargar tickets',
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
                          onPressed: () => provider.loadTickets(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredTickets = _filterTickets(provider.tickets);

                if (filteredTickets.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.support_agent_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No hay tickets disponibles',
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
                  itemCount: filteredTickets.length,
                  itemBuilder: (context, index) {
                    final ticket = filteredTickets[index];
                    return _buildTicketCard(ticket);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<ITTicket> _filterTickets(List<ITTicket> tickets) {
    return tickets.where((ticket) {
      final matchesSearch = _searchQuery.isEmpty ||
          ticket.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ticket.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesType = _selectedType == null || ticket.ticketType == _selectedType;
      final matchesStatus = _selectedStatus == null || ticket.status == _selectedStatus;

      return matchesSearch && matchesType && matchesStatus;
    }).toList();
  }

  Widget _buildTicketCard(ITTicket ticket) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getPriorityColor(ticket.priority),
          child: Icon(
            _getTicketIcon(ticket.ticketType),
            color: Colors.white,
          ),
        ),
        title: Text(
          ticket.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Tipo: ${ticket.ticketType.toUpperCase()} • Prioridad: ${ticket.priority.toUpperCase()}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'Estado: ${ticket.status.toUpperCase()}',
              style: TextStyle(
                fontSize: 12,
                color: _getStatusColor(ticket.status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showTicketDialog(ticket: ticket);
                break;
              case 'view':
                _showTicketDetails(ticket);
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
        onTap: () => _showTicketDetails(ticket),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'baja':
        return Colors.green;
      case 'media':
        return Colors.orange;
      case 'alta':
        return Colors.red;
      case 'critica':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'abierto':
        return Colors.blue;
      case 'en_progreso':
        return Colors.orange;
      case 'resuelto':
        return Colors.green;
      case 'cerrado':
        return Colors.grey;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getTicketIcon(String type) {
    switch (type) {
      case 'incidente':
        return Icons.warning;
      case 'solicitud':
        return Icons.request_page;
      case 'problema':
        return Icons.bug_report;
      case 'cambio':
        return Icons.change_circle;
      default:
        return Icons.support_agent;
    }
  }

  void _showTicketDialog({ITTicket? ticket}) {
    showDialog(
      context: context,
      builder: (context) => TicketFormDialog(ticket: ticket),
    );
  }

  void _showTicketDetails(ITTicket ticket) {
    showDialog(
      context: context,
      builder: (context) => TicketDetailsDialog(ticket: ticket),
    );
  }
}

// Ticket Form Dialog
class TicketFormDialog extends StatefulWidget {
  final ITTicket? ticket;

  const TicketFormDialog({super.key, this.ticket});

  @override
  State<TicketFormDialog> createState() => _TicketFormDialogState();
}

class _TicketFormDialogState extends State<TicketFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String _selectedType = 'incidente';
  String _selectedPriority = 'media';
  String _selectedStatus = 'abierto';

  final List<String> _ticketTypes = [
    'incidente',
    'solicitud',
    'problema',
    'cambio'
  ];

  final List<String> _priorities = [
    'baja',
    'media',
    'alta',
    'critica'
  ];

  final List<String> _statuses = [
    'abierto',
    'en_progreso',
    'resuelto',
    'cerrado',
    'cancelado'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.ticket?.title ?? '');
    _descriptionController = TextEditingController(text: widget.ticket?.description ?? '');
    _selectedType = widget.ticket?.ticketType ?? 'incidente';
    _selectedPriority = widget.ticket?.priority ?? 'media';
    _selectedStatus = widget.ticket?.status ?? 'abierto';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.ticket == null ? 'Nuevo Ticket' : 'Editar Ticket'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el título';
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
                  maxLines: 3,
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
                    labelText: 'Tipo de Ticket *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedType,
                  items: _ticketTypes.map((type) => DropdownMenuItem(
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
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Prioridad *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedPriority,
                  items: _priorities.map((priority) => DropdownMenuItem(
                    value: priority,
                    child: Text(priority.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPriority = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Estado *',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedStatus,
                  items: _statuses.map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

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
          onPressed: _saveTicket,
          child: Text(widget.ticket == null ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }

  void _saveTicket() {
    if (_formKey.currentState!.validate()) {
      final ticket = ITTicket(
        id: widget.ticket?.id ?? '',
        ticketNumber: widget.ticket?.ticketNumber ?? 'TKT-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text,
        description: _descriptionController.text,
        ticketType: _selectedType,
        category: 'general',
        priority: _selectedPriority,
        status: _selectedStatus,
        requesterId: widget.ticket?.requesterId ?? 'current_user',
        requesterName: widget.ticket?.requesterName ?? 'Usuario Actual',
        requesterEmail: widget.ticket?.requesterEmail ?? 'usuario@empresa.com',
        requesterDepartment: widget.ticket?.requesterDepartment ?? 'TI',
        relatedAssets: widget.ticket?.relatedAssets ?? [],
        escalated: widget.ticket?.escalated ?? false,
        attachments: widget.ticket?.attachments ?? [],
        tags: widget.ticket?.tags ?? [],
        customFields: widget.ticket?.customFields ?? {},
        createdAt: widget.ticket?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.ticket == null) {
        context.read<ITProvider>().createTicket(ticket);
      } else {
        context.read<ITProvider>().updateTicket(widget.ticket!.id, ticket);
      }

      Navigator.of(context).pop();
    }
  }
}

// Ticket Details Dialog
class TicketDetailsDialog extends StatelessWidget {
  final ITTicket ticket;

  const TicketDetailsDialog({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(ticket.title),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Número', ticket.ticketNumber),
            _buildDetailRow('Tipo', ticket.ticketType.toUpperCase()),
            _buildDetailRow('Prioridad', ticket.priority.toUpperCase()),
            _buildDetailRow('Estado', ticket.status.toUpperCase()),
            _buildDetailRow('Descripción', ticket.description),
            _buildDetailRow('Creado', ticket.createdAt.toString().split('.')[0]),
            _buildDetailRow('Actualizado', ticket.updatedAt.toString().split('.')[0]),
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
