import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../data/repositories/audit_repository_impl.dart';
import '../../domain/entities/audit_log_entity.dart';
import '../../services/automatic_audit_service.dart';

class SimplifiedAuditScreen extends StatefulWidget {
  const SimplifiedAuditScreen({Key? key}) : super(key: key);

  @override
  State<SimplifiedAuditScreen> createState() => _SimplifiedAuditScreenState();
}

class _SimplifiedAuditScreenState extends State<SimplifiedAuditScreen> {
  late AuditRepositoryImpl _repository;
  List<AuditLogEntity> _auditLogs = [];
  bool _isLoading = true;
  AuditModule? _selectedModule;
  
  final List<AuditModule> _modules = [
    AuditModule.employees,
    AuditModule.inventory,
    AuditModule.users,
    AuditModule.rolesPermissions,
  ];

  @override
  void initState() {
    super.initState();
    _repository = GetIt.instance<AuditRepositoryImpl>();
    _loadAuditLogs();
  }

  Future<void> _loadAuditLogs() async {
    setState(() => _isLoading = true);
    
    try {
      final logs = await _repository.getAuditLogs(
        module: _selectedModule,
        limit: 100,
      );
      setState(() {
        _auditLogs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando logs: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auditoría del Sistema'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Statistics Cards
          _buildStatisticsSection(),
          
          // Filters
          _buildFiltersSection(),
          
          // Audit Logs List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _auditLogs.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay logs de auditoría disponibles',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : _buildAuditLogsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    final totalLogs = _auditLogs.length;
    final uniqueUsers = _auditLogs.map((log) => log.userId).toSet().length;
    final criticalActions = _auditLogs.where((log) => 
        log.severity == AuditSeverity.high || log.severity == AuditSeverity.critical).length;
    final activeModules = _auditLogs.map((log) => log.module).toSet().length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Total Logs', totalLogs.toString(), Colors.blue)),
          Expanded(child: _buildStatCard('Usuarios', uniqueUsers.toString(), Colors.green)),
          Expanded(child: _buildStatCard('Críticos', criticalActions.toString(), Colors.red)),
          Expanded(child: _buildStatCard('Módulos', activeModules.toString(), Colors.orange)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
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
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<AuditModule?>(
                  value: _selectedModule,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por módulo',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<AuditModule?>(
                      value: null,
                      child: Text('Todos los módulos'),
                    ),
                    ..._modules.map((module) => DropdownMenuItem(
                      value: module,
                      child: Text(_getModuleName(module)),
                    )),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedModule = value);
                    _loadAuditLogs();
                  },
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _loadAuditLogs,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Botones de prueba para generar logs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _generateTestLoginLog,
                icon: const Icon(Icons.login, size: 16),
                label: const Text('Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _generateTestEmployeeLog,
                icon: const Icon(Icons.person_add, size: 16),
                label: const Text('Empleado'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _generateTestInventoryLog,
                icon: const Icon(Icons.inventory, size: 16),
                label: const Text('Inventario'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _generateTestDeleteLog,
                icon: const Icon(Icons.delete, size: 16),
                label: const Text('Eliminar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuditLogsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _auditLogs.length,
      itemBuilder: (context, index) {
        final log = _auditLogs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getSeverityColor(log.severity),
              child: Icon(
                _getActionIcon(log.action),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              '${log.userName} - ${_getActionName(log.action)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_getModuleName(log.module)} - ${log.description}'),
                Text(
                  _formatDateTime(log.timestamp),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Chip(
              label: Text(
                _getSeverityName(log.severity),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
              backgroundColor: _getSeverityColor(log.severity),
            ),
            onTap: () => _showLogDetails(log),
          ),
        );
      },
    );
  }

  void _showLogDetails(AuditLogEntity log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detalles del Log #${log.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Usuario', log.userName),
              _buildDetailRow('Rol', log.userRole),
              _buildDetailRow('Acción', _getActionName(log.action)),
              _buildDetailRow('Módulo', _getModuleName(log.module)),
              _buildDetailRow('Severidad', _getSeverityName(log.severity)),
              _buildDetailRow('Descripción', log.description),
              _buildDetailRow('Fecha/Hora', _formatDateTime(log.timestamp)),
              _buildDetailRow('IP', log.ipAddress),
              if (log.metadata?.isNotEmpty == true) ...[
                const SizedBox(height: 8),
                const Text(
                  'Metadata:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...log.metadata!.entries.map((entry) => 
                  _buildDetailRow(entry.key, entry.value.toString())),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _getSeverityColor(AuditSeverity severity) {
    switch (severity) {
      case AuditSeverity.low:
        return Colors.green;
      case AuditSeverity.medium:
        return Colors.orange;
      case AuditSeverity.high:
        return Colors.red;
      case AuditSeverity.critical:
        return Colors.red.shade900;
    }
  }

  String _getSeverityName(AuditSeverity severity) {
    switch (severity) {
      case AuditSeverity.low:
        return 'BAJO';
      case AuditSeverity.medium:
        return 'MEDIO';
      case AuditSeverity.high:
        return 'ALTO';
      case AuditSeverity.critical:
        return 'CRÍTICO';
    }
  }

  IconData _getActionIcon(AuditAction action) {
    switch (action) {
      case AuditAction.create:
        return Icons.add;
      case AuditAction.read:
        return Icons.visibility;
      case AuditAction.update:
        return Icons.edit;
      case AuditAction.delete:
        return Icons.delete;
      case AuditAction.login:
        return Icons.login;
      case AuditAction.logout:
        return Icons.logout;
      case AuditAction.downloadFile:
        return Icons.download;
      default:
        return Icons.info;
    }
  }

  String _getActionName(AuditAction action) {
    switch (action) {
      case AuditAction.create:
        return 'Crear';
      case AuditAction.read:
        return 'Leer';
      case AuditAction.update:
        return 'Actualizar';
      case AuditAction.delete:
        return 'Eliminar';
      case AuditAction.login:
        return 'Iniciar Sesión';
      case AuditAction.logout:
        return 'Cerrar Sesión';
      case AuditAction.downloadFile:
        return 'Descargar Archivo';
      default:
        return action.toString().split('.').last;
    }
  }

  String _getModuleName(AuditModule module) {
    switch (module) {
      case AuditModule.employees:
        return 'Empleados';
      case AuditModule.inventory:
        return 'Inventario';
      case AuditModule.users:
        return 'Usuarios';
      case AuditModule.rolesPermissions:
        return 'Roles y Permisos';
      case AuditModule.hrManagement:
        return 'Recursos Humanos';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // Métodos para generar logs de prueba
  void _generateTestLoginLog() {
    final auditService = AutomaticAuditService.instance;
    auditService.setCurrentUser('test_user_${DateTime.now().millisecondsSinceEpoch}', 'Usuario de Prueba', role: 'admin');
    _loadAuditLogs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Log de login generado')),
    );
  }

  void _generateTestEmployeeLog() {
    final auditService = AutomaticAuditService.instance;
    auditService.logEmployeeCreate({
      'name': 'Empleado Prueba ${DateTime.now().millisecondsSinceEpoch}',
      'position': 'Desarrollador',
      'department': 'IT'
    });
    _loadAuditLogs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Log de empleado creado')),
    );
  }

  void _generateTestInventoryLog() {
    final auditService = AutomaticAuditService.instance;
    auditService.logAssetCreate({
      'name': 'Activo Prueba ${DateTime.now().millisecondsSinceEpoch}',
      'type': 'Computadora',
      'brand': 'Dell'
    });
    _loadAuditLogs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Log de inventario creado')),
    );
  }

  void _generateTestDeleteLog() {
    final auditService = AutomaticAuditService.instance;
    auditService.logEmployeeDelete(
      'emp_${DateTime.now().millisecondsSinceEpoch}',
      'Empleado a Eliminar'
    );
    _loadAuditLogs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🗑️ Log de eliminación creado')),
    );
  }
}
