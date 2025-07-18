import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/permissions.dart';
import '../../widgets/permission_guard.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  bool _isLoading = false;
  List<AuditLogEntry> _logs = [];
  String _selectedFilter = 'all';
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadAuditLogs();
  }

  Future<void> _loadAuditLogs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simular carga de logs - en producción conectarías con tu API
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _logs = [
          AuditLogEntry(
            id: '1',
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
            userId: 'admin',
            userName: 'Administrador',
            action: 'LOGIN',
            resource: 'Sistema',
            details: 'Inicio de sesión exitoso',
            ipAddress: '192.168.1.100',
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          ),
          AuditLogEntry(
            id: '2',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            userId: 'user1',
            userName: 'Juan Pérez',
            action: 'CREATE',
            resource: 'Empleado',
            details: 'Creado nuevo empleado: María González',
            ipAddress: '192.168.1.101',
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          ),
          AuditLogEntry(
            id: '3',
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
            userId: 'user2',
            userName: 'Ana Martínez',
            action: 'UPDATE',
            resource: 'Activo',
            details: 'Actualizado estado de laptop Dell-001',
            ipAddress: '192.168.1.102',
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          ),
          AuditLogEntry(
            id: '4',
            timestamp: DateTime.now().subtract(const Duration(hours: 4)),
            userId: 'admin',
            userName: 'Administrador',
            action: 'DELETE',
            resource: 'Usuario',
            details: 'Eliminado usuario temporal: test_user',
            ipAddress: '192.168.1.100',
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          ),
          AuditLogEntry(
            id: '5',
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            userId: 'user3',
            userName: 'Carlos López',
            action: 'DOWNLOAD',
            resource: 'Reporte',
            details: 'Descargado reporte de inventario mensual',
            ipAddress: '192.168.1.103',
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          ),
        ];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar logs: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<AuditLogEntry> get _filteredLogs {
    List<AuditLogEntry> filtered = List.from(_logs);

    // Filtrar por tipo de acción
    if (_selectedFilter != 'all') {
      filtered = filtered.where((log) => log.action == _selectedFilter).toList();
    }

    // Filtrar por rango de fechas
    if (_dateRange != null) {
      filtered = filtered.where((log) {
        return log.timestamp.isAfter(_dateRange!.start) &&
               log.timestamp.isBefore(_dateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  void _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    
    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGuard(
      permission: Permission.viewAuditLogs,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Auditoría del Sistema'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadAuditLogs,
            ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {
                // Exportar logs
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exportando logs...')),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Filtros
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filtrar por acción',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('Todas las acciones')),
                        DropdownMenuItem(value: 'LOGIN', child: Text('Inicios de sesión')),
                        DropdownMenuItem(value: 'CREATE', child: Text('Creaciones')),
                        DropdownMenuItem(value: 'UPDATE', child: Text('Actualizaciones')),
                        DropdownMenuItem(value: 'DELETE', child: Text('Eliminaciones')),
                        DropdownMenuItem(value: 'DOWNLOAD', child: Text('Descargas')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedFilter = value!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(_dateRange == null ? 'Seleccionar fechas' : 'Fechas seleccionadas'),
                    onPressed: _selectDateRange,
                  ),
                  if (_dateRange != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _dateRange = null;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            // Estadísticas rápidas
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn('Total Logs', _filteredLogs.length.toString(), Colors.blue),
                      _buildStatColumn('Usuarios Únicos', _filteredLogs.map((l) => l.userId).toSet().length.toString(), Colors.green),
                      _buildStatColumn('Acciones Críticas', _filteredLogs.where((l) => l.action == 'DELETE').length.toString(), Colors.red),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Lista de logs
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredLogs.length,
                      itemBuilder: (context, index) {
                        final log = _filteredLogs[index];
                        return _buildLogCard(log);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildLogCard(AuditLogEntry log) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getActionColor(log.action),
          child: Icon(
            _getActionIcon(log.action),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          '${log.action} - ${log.resource}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Usuario: ${log.userName}'),
            Text('Fecha: ${_formatDateTime(log.timestamp)}'),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Detalles', log.details),
                _buildDetailRow('IP', log.ipAddress),
                _buildDetailRow('User Agent', log.userAgent),
                _buildDetailRow('Timestamp', log.timestamp.toIso8601String()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'LOGIN':
        return Colors.blue;
      case 'CREATE':
        return Colors.green;
      case 'UPDATE':
        return Colors.orange;
      case 'DELETE':
        return Colors.red;
      case 'DOWNLOAD':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'LOGIN':
        return Icons.login;
      case 'CREATE':
        return Icons.add;
      case 'UPDATE':
        return Icons.edit;
      case 'DELETE':
        return Icons.delete;
      case 'DOWNLOAD':
        return Icons.download;
      default:
        return Icons.info;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

class AuditLogEntry {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String userName;
  final String action;
  final String resource;
  final String details;
  final String ipAddress;
  final String userAgent;

  AuditLogEntry({
    required this.id,
    required this.timestamp,
    required this.userId,
    required this.userName,
    required this.action,
    required this.resource,
    required this.details,
    required this.ipAddress,
    required this.userAgent,
  });
}
