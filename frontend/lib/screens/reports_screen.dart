import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/asset_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/attendance_provider.dart';
import '../widgets/navigation_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  void _loadAllData() {
    Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
    Provider.of<AssetProvider>(context, listen: false).fetchAssets();
    Provider.of<InventoryProvider>(context, listen: false).fetchConsumables();
    Provider.of<AttendanceProvider>(context, listen: false).fetchAttendance();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: RefreshIndicator(
        onRefresh: () async => _loadAllData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header mejorado
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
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
                        Icons.analytics,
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
                            'Reportes y Análisis',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Análisis de datos y reportes del sistema',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Resto del contenido
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reportes y Estadísticas',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Análisis y métricas del sistema ERP',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Implementar exportación
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Funcionalidad de exportación pendiente'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Exportar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _loadAllData(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Actualizar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // KPI Cards
              const Text(
                'Indicadores Clave',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Consumer4<EmployeeProvider, AssetProvider, InventoryProvider, AttendanceProvider>(
                builder: (context, employeeProvider, assetProvider, inventoryProvider, attendanceProvider, child) {
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      StatCard(
                        title: 'Empleados Activos',
                        value: employeeProvider.employees.where((e) => e.status == 'activo').length.toString(),
                        icon: Icons.people,
                        color: Colors.blue,
                        // subtitle removed
                      ),
                      StatCard(
                        title: 'Activos Disponibles',
                        value: assetProvider.assets.where((a) => a.status == 'disponible').length.toString(),
                        icon: Icons.inventory,
                        color: Colors.green,
                        // subtitle removed
                      ),
                      StatCard(
                        title: 'Productos Bajo Stock',
                        value: inventoryProvider.lowStockItems.length.toString(),
                        icon: Icons.warning,
                        color: Colors.orange,
                        // subtitle removed
                      ),
                      StatCard(
                        title: 'Asistencia Hoy',
                        value: attendanceProvider.getAttendanceStats()['present']?.toString() ?? '0',
                        icon: Icons.access_time,
                        color: Colors.purple,
                        // subtitle removed
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),

              // Employee Status Chart
              const Text(
                'Estado de Empleados',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Consumer<EmployeeProvider>(
                builder: (context, employeeProvider, child) {
                  final employees = employeeProvider.employees;
                  if (employees.isEmpty) {
                    return const Center(child: Text('No hay datos de empleados'));
                  }

                  final active = employees.where((e) => e.status == 'activo').length;
                  final inactive = employees.where((e) => e.status == 'inactivo').length;
                  final onLeave = employees.where((e) => e.status == 'vacaciones').length;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildStatusRow('Activos', active, Colors.green, employees.length),
                          const SizedBox(height: 8),
                          _buildStatusRow('Inactivos', inactive, Colors.red, employees.length),
                          const SizedBox(height: 8),
                          _buildStatusRow('En Vacaciones', onLeave, Colors.blue, employees.length),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              // Asset Status Chart
              const Text(
                'Estado de Activos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Consumer<AssetProvider>(
                builder: (context, assetProvider, child) {
                  final assets = assetProvider.assets;
                  if (assets.isEmpty) {
                    return const Center(child: Text('No hay datos de activos'));
                  }

                  final available = assets.where((a) => a.status == 'disponible').length;
                  final inUse = assets.where((a) => a.status == 'en_uso').length;
                  final maintenance = assets.where((a) => a.status == 'mantenimiento').length;
                  final repair = assets.where((a) => a.status == 'reparacion').length;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildStatusRow('Disponibles', available, Colors.green, assets.length),
                          const SizedBox(height: 8),
                          _buildStatusRow('En Uso', inUse, Colors.blue, assets.length),
                          const SizedBox(height: 8),
                          _buildStatusRow('Mantenimiento', maintenance, Colors.orange, assets.length),
                          const SizedBox(height: 8),
                          _buildStatusRow('Reparación', repair, Colors.red, assets.length),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              // Inventory Alerts
              const Text(
                'Alertas de Inventario',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Consumer<InventoryProvider>(
                builder: (context, inventoryProvider, child) {
                  final lowStockItems = inventoryProvider.lowStockItems;
                  final outOfStockItems = inventoryProvider.outOfStockItems;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (outOfStockItems.isNotEmpty) ...[
                            Row(
                              children: [
                                Icon(Icons.error, color: Colors.red),
                                const SizedBox(width: 8),
                                Text(
                                  'Productos Sin Stock (${outOfStockItems.length})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...outOfStockItems.take(3).map((item) => 
                              Padding(
                                padding: const EdgeInsets.only(left: 32, bottom: 4),
                                child: Text('• ${item.name}'),
                              ),
                            ),
                            if (outOfStockItems.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(left: 32),
                                child: Text('• Y ${outOfStockItems.length - 3} más...'),
                              ),
                            const SizedBox(height: 16),
                          ],
                          if (lowStockItems.isNotEmpty) ...[
                            Row(
                              children: [
                                Icon(Icons.warning, color: Colors.orange),
                                const SizedBox(width: 8),
                                Text(
                                  'Productos con Stock Bajo (${lowStockItems.length})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...lowStockItems.take(3).map((item) => 
                              Padding(
                                padding: const EdgeInsets.only(left: 32, bottom: 4),
                                child: Text('• ${item.name} (${item.currentStock} ${item.unit})'),
                              ),
                            ),
                            if (lowStockItems.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(left: 32),
                                child: Text('• Y ${lowStockItems.length - 3} más...'),
                              ),
                          ],
                          if (outOfStockItems.isEmpty && lowStockItems.isEmpty)
                            const Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Text(
                                  'Todos los productos tienen stock suficiente',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, int count, Color color, int total) {
    final percentage = total > 0 ? (count / total) : 0.0;
    
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            count.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
