import 'package:flutter/material.dart';
import '../../../../core/services/offline_service.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/services/localization_service.dart';

/// Widget that shows offline status and sync capabilities
class OfflineStatusWidget extends StatelessWidget {
  const OfflineStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ConnectivityBuilder(
      builder: (context, isOnline) {
        return ValueListenableBuilder<bool>(
          valueListenable: OfflineService.instance.isSyncingNotifier,
          builder: (context, isSyncing, child) {
            return ValueListenableBuilder<int>(
              valueListenable: OfflineService.instance.pendingActionsCountNotifier,
              builder: (context, pendingCount, child) {
                return ValueListenableBuilder<DateTime?>(
                  valueListenable: OfflineService.instance.lastSyncNotifier,
                  builder: (context, lastSync, child) {
                    return Card(
                      margin: const EdgeInsets.all(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildHeader(context, l10n, isOnline, isSyncing),
                            const SizedBox(height: 16),
                            _buildConnectionStatus(context, l10n, isOnline),
                            const SizedBox(height: 8),
                            _buildSyncStatus(context, l10n, isSyncing, pendingCount),
                            if (lastSync != null) ...[
                              const SizedBox(height: 8),
                              _buildLastSync(context, l10n, lastSync),
                            ],
                            if (!isOnline && pendingCount > 0) ...[
                              const SizedBox(height: 16),
                              _buildPendingChangesInfo(context, l10n, pendingCount),
                            ],
                            if (isOnline && pendingCount > 0) ...[
                              const SizedBox(height: 16),
                              _buildSyncButton(context, l10n, isSyncing),
                            ],
                            if (!isOnline) ...[
                              const SizedBox(height: 16),
                              _buildOfflineInfo(context, l10n),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, bool isOnline, bool isSyncing) {
    IconData icon;
    Color color;
    String status;

    if (isSyncing) {
      icon = Icons.sync;
      color = Colors.blue;
      status = l10n.syncInProgress;
    } else if (isOnline) {
      icon = Icons.cloud_done;
      color = Colors.green;
      status = 'Online';
    } else {
      icon = Icons.cloud_off;
      color = Colors.orange;
      status = l10n.offlineMode;
    }

    return Row(
      children: [
        if (isSyncing)
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          )
        else
          Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            status,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionStatus(BuildContext context, AppLocalizations l10n, bool isOnline) {
    return Row(
      children: [
        Icon(
          isOnline ? Icons.wifi : Icons.wifi_off,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          isOnline ? 'Conectado' : 'Sin conexión',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSyncStatus(BuildContext context, AppLocalizations l10n, bool isSyncing, int pendingCount) {
    String statusText;
    Color statusColor;

    if (isSyncing) {
      statusText = l10n.syncInProgress;
      statusColor = Colors.blue;
    } else if (pendingCount > 0) {
      statusText = l10n.dataOutOfSync;
      statusColor = Colors.orange;
    } else {
      statusText = 'Sincronizado';
      statusColor = Colors.green;
    }

    return Row(
      children: [
        Icon(
          Icons.sync_alt,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          statusText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: statusColor,
          ),
        ),
      ],
    );
  }

  Widget _buildLastSync(BuildContext context, AppLocalizations l10n, DateTime lastSync) {
    final timeAgo = LocalizationUtils.getRelativeTime(context, lastSync);
    
    return Row(
      children: [
        Icon(
          Icons.history,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          '${l10n.lastSync}: $timeAgo',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildPendingChangesInfo(BuildContext context, AppLocalizations l10n, int pendingCount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.pending_actions,
            color: Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.workingOffline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$pendingCount cambios pendientes',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncButton(BuildContext context, AppLocalizations l10n, bool isSyncing) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isSyncing ? null : () => _handleSync(context),
        icon: Icon(isSyncing ? Icons.sync : Icons.sync),
        label: Text(isSyncing ? l10n.syncInProgress : l10n.syncData),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildOfflineInfo(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Colors.blue,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Trabajando sin conexión. Los cambios se sincronizarán automáticamente cuando se restablezca la conexión.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.blue[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSync(BuildContext context) {
    // Here you would call the actual sync method
    // For now, we just trigger the service sync
    OfflineService.instance.syncPendingActions();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.syncInProgress),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Simple offline demo screen
class OfflineDemoScreen extends StatefulWidget {
  const OfflineDemoScreen({super.key});

  @override
  State<OfflineDemoScreen> createState() => _OfflineDemoScreenState();
}

class _OfflineDemoScreenState extends State<OfflineDemoScreen> {
  int _offlineAssetCount = 0;

  @override
  void initState() {
    super.initState();
    _loadOfflineData();
  }

  Future<void> _loadOfflineData() async {
    // Simulate loading offline assets count
    final offlineData = await OfflineService.instance.getAllOfflineData('it_asset_');
    setState(() {
      _offlineAssetCount = offlineData.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.offlineMode),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const OfflineStatusWidget(),
            
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Datos Offline',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    ListTile(
                      leading: const Icon(Icons.devices_other),
                      title: Text(l10n.assets),
                      trailing: Text('$_offlineAssetCount'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    
                    const Divider(),
                    
                    ListTile(
                      leading: const Icon(Icons.storage),
                      title: const Text('Tamaño del Cache'),
                      trailing: FutureBuilder<int>(
                        future: OfflineService.instance.getOfflineDataSize(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final sizeKB = (snapshot.data! / 1024).round();
                            return Text('${sizeKB}KB');
                          }
                          return const Text('--');
                        },
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),

            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Acciones Disponibles',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    ListTile(
                      leading: const Icon(Icons.add),
                      title: const Text('Simular Crear Activo'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _simulateCreateAsset(),
                      contentPadding: EdgeInsets.zero,
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.edit),
                      title: const Text('Simular Editar Activo'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _simulateEditAsset(),
                      contentPadding: EdgeInsets.zero,
                    ),
                    
                    ListTile(
                      leading: const Icon(Icons.delete),
                      title: const Text('Limpiar Cache'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _clearCache(),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simulateCreateAsset() async {
    // Simulate creating an asset offline
    final assetData = {
      'id': 'temp_${DateTime.now().millisecondsSinceEpoch}',
      'name': 'Laptop Demo',
      'type': 'laptop',
      'status': 'available',
      'created_offline': true,
    };

    await OfflineService.instance.storeOfflineData(
      'it_asset_${assetData['id']}',
      assetData,
    );

    // Add pending action
    await OfflineService.instance.storePendingAction(
      PendingAction(
        id: 'create_${DateTime.now().millisecondsSinceEpoch}',
        type: PendingActionType.create,
        entityType: 'it_asset',
        entityId: assetData['id']! as String,
        data: assetData,
        createdAt: DateTime.now(),
      ),
    );

    await _loadOfflineData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activo creado offline - Se sincronizará cuando esté conectado'),
        ),
      );
    }
  }

  Future<void> _simulateEditAsset() async {
    // Simulate editing an asset offline
    final editData = {
      'id': 'asset_123',
      'name': 'Laptop Editado',
      'status': 'maintenance',
      'edited_offline': true,
    };

    await OfflineService.instance.storeOfflineData(
      'it_asset_${editData['id']}',
      editData,
    );

    // Add pending action
    await OfflineService.instance.storePendingAction(
      PendingAction(
        id: 'update_${DateTime.now().millisecondsSinceEpoch}',
        type: PendingActionType.update,
        entityType: 'it_asset',
        entityId: editData['id']! as String,
        data: editData,
        createdAt: DateTime.now(),
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activo editado offline - Cambios pendientes de sincronización'),
        ),
      );
    }
  }

  Future<void> _clearCache() async {
    await OfflineService.instance.clearOfflineData();
    await _loadOfflineData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache limpiado'),
        ),
      );
    }
  }
}
