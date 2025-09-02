// 🏗️ Clean Architecture - Audit Module
// 📁 Presentation Layer - Simplified Audit Screen

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../domain/entities/audit_log_entity.dart';
import '../../data/repositories/audit_repository_impl.dart';
import '../../services/automatic_audit_service.dart';

class SimplifiedAuditScreen extends StatefulWidget {
  const SimplifiedAuditScreen({super.key});

  @override
  State<SimplifiedAuditScreen> createState() => _SimplifiedAuditScreenState();
}

class _SimplifiedAuditScreenState extends State<SimplifiedAuditScreen> {
  late final AuditRepositoryImpl _auditRepository;
  List<AuditLogEntity> _auditLogs = [];
  Map<String, dynamic> _auditStats = {};
  bool _isLoading = true;
  String? _error;
  AuditModule? _selectedModule;

  @override
  void initState() {
    super.initState();
    _auditRepository = GetIt.instance<AuditRepositoryImpl>();
    _loadAuditData();
  }

  Future<void> _loadAuditData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final logs = await _auditRepository.getAuditLogs(
        module: _selectedModule,
        limit: 50,
      );
      
      final stats = await _auditRepository.getAuditStats();

      setState(() {
        _auditLogs = logs;
        _auditStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error cargando datos de auditoría: $e';
        _isLoading = false;
      });
    }
  }

  void _generateTestLog(String type) {
    final service = GetIt.instance.get<AutomaticAuditService>();
    
    // Establecer usuario de prueba si no existe
    service.setCurrentUser('test_user', 'Usuario Prueba', role: 'manager');
    
    switch (type) {
      case 'login':
        service.logLogin('user_${DateTime.now().millisecondsSinceEpoch}', 'Nuevo Usuario Test');
        break;
      case 'employee_create':
        service.logEmployeeCreate({
          'id': 'emp_${DateTime.now().millisecondsSinceEpoch}',
          'name': 'Empleado Test ${DateTime.now().minute}',
          'position': 'Desarrollador',
        });
        break;
      case 'asset_update':
        service.logAssetUpdate(
          'asset_${DateTime.now().millisecondsSinceEpoch}',
          {'status': 'activo', 'location': 'Oficina Principal'},
        );
        break;
      case 'user_delete':
        service.logUserUpdate(
          'user_${DateTime.now().millisecondsSinceEpoch}',
          {'status': 'deleted', 'deleted_by': 'admin'},
        );
        break;
      case 'file_download':
        service.logFileDownload(
          'reporte_${DateTime.now().day}_${DateTime.now().month}.pdf',
          '/downloads/reportes/',
        );
        break;
    }
    
    // Recargar logs después de generar uno nuevo
    _loadAuditData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Log de $type generado exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 24),
                
                // Stats Cards
                _buildStatsCards(),
                const SizedBox(height: 24),
                
                // Filter
                _buildFilter(),
                const SizedBox(height: 16),
                
                // Logs List
                Expanded(
                  child: _buildLogsList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const SizedBox(width: 16),
        const Icon(Icons.security, color: Colors.white, size: 32),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Auditoría del Sistema',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Registro de actividades y operaciones del sistema',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        // Botón para generar logs de prueba
        PopupMenuButton<String>(
          icon: const Icon(Icons.science, color: Colors.white),
          tooltip: 'Generar logs de prueba',
          onSelected: (value) => _generateTestLog(value),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'login',
              child: Row(
                children: [
                  Icon(Icons.login, size: 16),
                  SizedBox(width: 8),
                  Text('Simular Login'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'employee_create',
              child: Row(
                children: [
                  Icon(Icons.person_add, size: 16),
                  SizedBox(width: 8),
                  Text('Crear Empleado'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'asset_update',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16),
                  SizedBox(width: 8),
                  Text('Actualizar Activo'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'user_delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16),
                  SizedBox(width: 8),
                  Text('Eliminar Usuario'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'file_download',
              child: Row(
                children: [
                  Icon(Icons.download, size: 16),
                  SizedBox(width: 8),
                  Text('Descargar Archivo'),
                ],
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: _loadAuditData,
          icon: const Icon(Icons.refresh, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    if (_isLoading) {
      return const Row(
        children: [
          Expanded(child: _StatsCardSkeleton()),
          SizedBox(width: 16),
          Expanded(child: _StatsCardSkeleton()),
          SizedBox(width: 16),
          Expanded(child: _StatsCardSkeleton()),
          SizedBox(width: 16),
          Expanded(child: _StatsCardSkeleton()),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _StatsCard(
            title: 'Total Logs',
            value: '${_auditStats['total_logs'] ?? 0}',
            icon: Icons.list_alt,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatsCard(
            title: 'Usuarios Únicos',
            value: '${_auditStats['unique_users'] ?? 0}',
            icon: Icons.people,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatsCard(
            title: 'Acciones Críticas',
            value: '${_auditStats['critical_actions'] ?? 0}',
            icon: Icons.warning,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatsCard(
            title: 'Módulos Activos',
            value: '${(_auditStats['modules'] as List?)?.length ?? 0}',
            icon: Icons.apps,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildFilter() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.filter_list),
            const SizedBox(width: 16),
            const Text('Filtrar por módulo:'),
            const SizedBox(width: 16),
            DropdownButton<AuditModule?>(
              value: _selectedModule,
              hint: const Text('Todos los módulos'),
              items: [
                const DropdownMenuItem<AuditModule?>(
                  value: null,
                  child: Text('Todos los módulos'),
                ),
                ...AuditModule.values.map((module) => DropdownMenuItem(
                  value: module,
                  child: Text(_getModuleName(module)),
                )),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedModule = value;
                });
                _loadAuditData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogsList() {
    if (_isLoading) {
      return const Card(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_error != null) {
      return Card(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(_error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadAuditData,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_auditLogs.isEmpty) {
      return const Card(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text('No hay logs de auditoría disponibles'),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: ListView.builder(
        itemCount: _auditLogs.length,
        itemBuilder: (context, index) {
          final log = _auditLogs[index];
          return _LogTile(log: log);
        },
      ),
    );
  }

  String _getModuleName(AuditModule module) {
    switch (module) {
      case AuditModule.employees:
        return 'Empleados';
      case AuditModule.inventory:
        return 'Inventario';
      case AuditModule.users:
        return 'Usuarios';
      case AuditModule.hrManagement:
        return 'Recursos Humanos';
      case AuditModule.rolesPermissions:
        return 'Roles y Permisos';
    }
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const Spacer(),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCardSkeleton extends StatelessWidget {
  const _StatsCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 40,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: 80,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final AuditLogEntity log;

  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getSeverityColor(log.severity),
        child: Icon(
          _getActionIcon(log.action),
          color: Colors.white,
          size: 20,
        ),
      ),
      title: Text(log.description),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${log.userName} (${log.userRole})'),
          Text(
            _formatDateTime(log.timestamp),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Chip(
            label: Text(
              _getModuleName(log.module),
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: _getModuleColor(log.module),
          ),
          if (log.targetId != null)
            Text(
              'ID: ${log.targetId}',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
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
        return Colors.red[900]!;
    }
  }

  IconData _getActionIcon(AuditAction action) {
    switch (action) {
      case AuditAction.login:
        return Icons.login;
      case AuditAction.logout:
        return Icons.logout;
      case AuditAction.create:
        return Icons.add;
      case AuditAction.update:
        return Icons.edit;
      case AuditAction.delete:
        return Icons.delete;
      case AuditAction.downloadFile:
        return Icons.download;
      case AuditAction.read:
        return Icons.visibility;
      default:
        return Icons.info;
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
      case AuditModule.hrManagement:
        return 'Recursos Humanos';
      case AuditModule.rolesPermissions:
        return 'Roles y Permisos';
    }
  }

  Color _getModuleColor(AuditModule module) {
    switch (module) {
      case AuditModule.employees:
        return Colors.blue[100]!;
      case AuditModule.inventory:
        return Colors.green[100]!;
      case AuditModule.users:
        return Colors.purple[100]!;
      case AuditModule.hrManagement:
        return Colors.orange[100]!;
      case AuditModule.rolesPermissions:
        return Colors.red[100]!;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
