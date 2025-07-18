import 'package:flutter/material.dart';
import '../services/it_service.dart';

class ITMonitoringScreen extends StatefulWidget {
  const ITMonitoringScreen({super.key});

  @override
  State<ITMonitoringScreen> createState() => _ITMonitoringScreenState();
}

class _ITMonitoringScreenState extends State<ITMonitoringScreen> {
  Map<String, dynamic>? _camerasStatus;
  Map<String, dynamic>? _networkScan;
  bool _isLoadingCameras = false;
  bool _isLoadingNetwork = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCamerasStatus();
    _loadNetworkScan();
  }

  Future<void> _loadCamerasStatus() async {
    setState(() {
      _isLoadingCameras = true;
      _errorMessage = null;
    });

    try {
      final status = await ITService.getCamerasStatus();
      setState(() {
        _camerasStatus = status;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar estado de cámaras: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoadingCameras = false;
      });
    }
  }

  Future<void> _loadNetworkScan() async {
    setState(() {
      _isLoadingNetwork = true;
      _errorMessage = null;
    });

    try {
      final scan = await ITService.getNetworkScan();
      setState(() {
        _networkScan = scan;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al realizar escaneo de red: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoadingNetwork = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoreo de TI'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadCamerasStatus();
              _loadNetworkScan();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            _loadCamerasStatus(),
            _loadNetworkScan(),
          ]);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade600),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade600),
                        ),
                      ),
                    ],
                  ),
                ),

              // Estado de Cámaras
              _buildSectionHeader('Estado de Cámaras', Icons.videocam),
              const SizedBox(height: 8),
              _buildCamerasStatusCard(),
              
              const SizedBox(height: 24),

              // Escaneo de Red
              _buildSectionHeader('Escaneo de Red', Icons.wifi_find),
              const SizedBox(height: 8),
              _buildNetworkScanCard(),
              
              const SizedBox(height: 24),

              // Acciones Rápidas
              _buildSectionHeader('Acciones Rápidas', Icons.flash_on),
              const SizedBox(height: 8),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.purple.shade700),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.purple.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildCamerasStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoadingCameras)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_camerasStatus != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total de Cámaras: ${_camerasStatus!['total_cameras'] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Icon(
                    Icons.videocam,
                    color: Colors.purple.shade600,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusItem(
                      'Activas',
                      '${_camerasStatus!['active_cameras'] ?? 0}',
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'Inactivas',
                      '${_camerasStatus!['inactive_cameras'] ?? 0}',
                      Colors.red,
                      Icons.cancel,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'En Mantenimiento',
                      '${_camerasStatus!['maintenance_cameras'] ?? 0}',
                      Colors.orange,
                      Icons.build,
                    ),
                  ),
                ],
              ),
            ] else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No se pudo cargar el estado de las cámaras'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkScanCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoadingNetwork)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_networkScan != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dispositivos Encontrados: ${_networkScan!['total_devices'] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Icon(
                    Icons.wifi_find,
                    color: Colors.purple.shade600,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusItem(
                      'Online',
                      '${_networkScan!['online_devices'] ?? 0}',
                      Colors.green,
                      Icons.wifi,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'Offline',
                      '${_networkScan!['offline_devices'] ?? 0}',
                      Colors.red,
                      Icons.wifi_off,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'Desconocidos',
                      '${_networkScan!['unknown_devices'] ?? 0}',
                      Colors.orange,
                      Icons.help_outline,
                    ),
                  ),
                ],
              ),
              if (_networkScan!['scan_time'] != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Último escaneo: ${_networkScan!['scan_time']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ] else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No se pudo realizar el escaneo de red'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Escanear Red',
                    Icons.wifi_find,
                    Colors.blue,
                    _loadNetworkScan,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    'Estado Cámaras',
                    Icons.videocam,
                    Colors.green,
                    _loadCamerasStatus,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Ping Test',
                    Icons.network_ping,
                    Colors.orange,
                    () => _showComingSoon('Ping Test'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    'Configurar Alertas',
                    Icons.notifications,
                    Colors.purple,
                    () => _showComingSoon('Configurar Alertas'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  void _showComingSoon(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: Text('La funcionalidad "$feature" estará disponible pronto.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
