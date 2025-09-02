// 🏗️ Clean Architecture - Audit Module
// 📁 Presentation Layer - Audit Screen

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../domain/entities/audit_log_entity.dart';
import '../cubit/audit_cubit.dart';

/// Pantalla principal de auditoría
class AuditScreen extends StatelessWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuditCubit>(
      create: (_) => GetIt.instance<AuditCubit>()..getAuditLogs(),
      child: const _AuditScreenView(),
    );
  }
}

class _AuditScreenView extends StatefulWidget {
  const _AuditScreenView();

  @override
  State<_AuditScreenView> createState() => _AuditScreenViewState();
}

class _AuditScreenViewState extends State<_AuditScreenView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // Cargar más datos
      context.read<AuditCubit>().getAuditLogs(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auditoría del Sistema'),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            tooltip: _showFilters ? 'Ocultar filtros' : 'Mostrar filtros',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AuditCubit>().refresh();
            },
            tooltip: 'Actualizar',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Registros', icon: Icon(Icons.list)),
            Tab(text: 'Estadísticas', icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_showFilters)
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text('Filtros - Por implementar'),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLogsTab(),
                _buildStatsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogsTab() {
    return BlocBuilder<AuditCubit, AuditState>(
      builder: (context, state) {
        if (state is AuditLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is AuditError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<AuditCubit>().refresh(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final auditLogs = state.auditLogs;
        
        if (auditLogs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No hay registros de auditoría',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Los registros aparecerán aquí cuando se registren actividades',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AuditCubit>().refresh();
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: auditLogs.length + (state is AuditLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == auditLogs.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final auditLog = auditLogs[index];
              return _buildAuditLogItem(auditLog);
            },
          ),
        );
      },
    );
  }

  Widget _buildAuditLogItem(AuditLogEntity auditLog) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getSeverityColor(auditLog.severity),
          child: Icon(
            _getActionIcon(auditLog.action),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          auditLog.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Usuario: ${auditLog.userName}'),
            Text('Módulo: ${auditLog.module.name}'),
            Text('Fecha: ${auditLog.timestamp.toString()}'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showAuditLogDetails(context, auditLog),
      ),
    );
  }

  Widget _buildStatsTab() {
    return BlocBuilder<AuditCubit, AuditState>(
      builder: (context, state) {
        if (state is AuditStatsLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is AuditStatsLoaded) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Estadísticas Generales',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('Total de registros: ${state.stats.totalLogs}'),
                        Text('Usuarios únicos: ${state.stats.uniqueUsers}'),
                        Text('Módulos activos: ${state.stats.activeModules}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.analytics,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'Estadísticas no disponibles',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<AuditCubit>().getAuditStats();
                },
                child: const Text('Cargar estadísticas'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAuditLogDetails(BuildContext context, AuditLogEntity auditLog) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalle de Auditoría'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Usuario', auditLog.userName),
              _buildDetailRow('Rol', auditLog.userRole),
              _buildDetailRow('Módulo', auditLog.module.name),
              _buildDetailRow('Acción', auditLog.action.name),
              _buildDetailRow('Severidad', auditLog.severity.name),
              _buildDetailRow('Descripción', auditLog.description),
              if (auditLog.targetId != null)
                _buildDetailRow('ID Objetivo', auditLog.targetId!),
              if (auditLog.targetType != null)
                _buildDetailRow('Tipo Objetivo', auditLog.targetType!),
              _buildDetailRow('IP', auditLog.ipAddress),
              _buildDetailRow('User Agent', auditLog.userAgent),
              _buildDetailRow('Fecha', auditLog.timestamp.toString()),
              if (auditLog.metadata != null && auditLog.metadata!.isNotEmpty)
                const SizedBox(height: 16),
              if (auditLog.metadata != null && auditLog.metadata!.isNotEmpty)
                const Text(
                  'Metadatos:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              if (auditLog.metadata != null && auditLog.metadata!.isNotEmpty)
                ...auditLog.metadata!.entries.map(
                  (entry) => _buildDetailRow(entry.key, entry.value.toString()),
                ),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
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
        return Colors.purple;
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
      case AuditAction.uploadFile:
        return Icons.upload_file;
      case AuditAction.downloadFile:
        return Icons.download;
      case AuditAction.deleteFile:
        return Icons.delete_forever;
      case AuditAction.viewFile:
        return Icons.visibility;
      default:
        return Icons.info;
    }
  }
}
