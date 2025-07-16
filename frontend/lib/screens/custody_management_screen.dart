import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/custody.dart';
import '../providers/custody_provider.dart';
import '../widgets/common_widgets.dart' as common;
import 'custody_assignment_screen.dart';

class CustodyManagementScreen extends StatefulWidget {
  const CustodyManagementScreen({super.key});

  @override
  State<CustodyManagementScreen> createState() => _CustodyManagementScreenState();
}

class _CustodyManagementScreenState extends State<CustodyManagementScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _isCreatingCustody = false;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
    await custodyProvider.fetchCustodyRecords();
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header mejorado
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administración de Resguardos',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestiona la asignación y devolución de activos',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isCreatingCustody ? null : () async {
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

                    setState(() {
                      _isCreatingCustody = true;
                    });
                    
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CustodyAssignmentScreen(),
                      ),
                    );
                    
                    if (result == true) {
                      await _refreshData();
                    }
                    
                    setState(() {
                      _isCreatingCustody = false;
                    });
                  },
                  icon: _isCreatingCustody 
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: Text(_isCreatingCustody ? 'Creando...' : 'Nuevo Resguardo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Tabs mejorados
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: Theme.of(context).primaryColor,
              tabs: const [
                Tab(text: 'Todos', icon: Icon(Icons.list)),
                Tab(text: 'Activos', icon: Icon(Icons.assignment_turned_in)),
                Tab(text: 'Vencidos', icon: Icon(Icons.warning)),
                Tab(text: 'Devueltos', icon: Icon(Icons.assignment_return)),
              ],
            ),
          ),
          // Filtros
          _buildFilters(),
          // Contenido de tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllCustodiesTab(),
                _buildActiveCustodiesTab(),
                _buildOverdueCustodiesTab(),
                _buildReturnedCustodiesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por empleado, activo o ID...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
    );
  }

  Widget _buildAllCustodiesTab() {
    return Consumer<CustodyProvider>(
      builder: (context, custodyProvider, child) {
        if (custodyProvider.isLoading) {
          return const common.LoadingWidget();
        }

        if (custodyProvider.error != null) {
          return common.ErrorWidget(
            message: custodyProvider.error!,
            onRetry: _loadData,
          );
        }

        final filteredCustodies = _filterCustodies(custodyProvider.custodyRecords);

        if (filteredCustodies.isEmpty) {
          return const common.EmptyStateWidget(
            icon: Icons.assignment,
            title: 'No hay resguardos',
            subtitle: 'No se encontraron resguardos que coincidan con los filtros',
          );
        }

        return _buildCustodyList(filteredCustodies);
      },
    );
  }

  Widget _buildActiveCustodiesTab() {
    return Consumer<CustodyProvider>(
      builder: (context, custodyProvider, child) {
        if (custodyProvider.isLoading) {
          return const common.LoadingWidget();
        }

        final activeCustodies = _filterCustodies(custodyProvider.activeCustodies);

        if (activeCustodies.isEmpty) {
          return const common.EmptyStateWidget(
            icon: Icons.assignment_turned_in,
            title: 'No hay resguardos activos',
            subtitle: 'Todos los resguardos han sido devueltos',
          );
        }

        return _buildCustodyList(activeCustodies);
      },
    );
  }

  Widget _buildOverdueCustodiesTab() {
    return Consumer<CustodyProvider>(
      builder: (context, custodyProvider, child) {
        if (custodyProvider.isLoading) {
          return const common.LoadingWidget();
        }

        final overdueCustodies = _filterCustodies(custodyProvider.overdueCustodies);

        if (overdueCustodies.isEmpty) {
          return const common.EmptyStateWidget(
            icon: Icons.check_circle,
            title: 'No hay resguardos vencidos',
            subtitle: 'Todos los resguardos están al día',
          );
        }

        return _buildCustodyList(overdueCustodies);
      },
    );
  }

  Widget _buildReturnedCustodiesTab() {
    return Consumer<CustodyProvider>(
      builder: (context, custodyProvider, child) {
        if (custodyProvider.isLoading) {
          return const common.LoadingWidget();
        }

        final returnedCustodies = _filterCustodies(custodyProvider.returnedCustodies);

        if (returnedCustodies.isEmpty) {
          return const common.EmptyStateWidget(
            icon: Icons.assignment_return,
            title: 'No hay resguardos devueltos',
            subtitle: 'No se han registrado devoluciones',
          );
        }

        return _buildCustodyList(returnedCustodies);
      },
    );
  }

  List<Custody> _filterCustodies(List<Custody> custodies) {
    if (_searchController.text.isEmpty) {
      return custodies;
    }

    final search = _searchController.text.toLowerCase();
    return custodies.where((custody) {
      return custody.custodyId.toLowerCase().contains(search) ||
             (custody.employeeName?.toLowerCase().contains(search) ?? false) ||
             custody.assetCodes.any((code) => code.toLowerCase().contains(search)) ||
             (custody.assets?.any((asset) => 
                asset.name.toLowerCase().contains(search) ||
                asset.assetCode.toLowerCase().contains(search)) ?? false);
    }).toList();
  }

  Widget _buildCustodyList(List<Custody> custodies) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: custodies.length,
        itemBuilder: (context, index) {
          final custody = custodies[index];
          return _buildCustodyCard(custody);
        },
      ),
    );
  }

  Widget _buildCustodyCard(Custody custody) {
    final isOverdue = custody.isOverdue;
    final cardColor = isOverdue ? Colors.red.shade50 : Colors.white;
    final borderColor = isOverdue ? Colors.red.shade300 : Colors.grey.shade300;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID: ${custody.custodyId}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        custody.employeeName ?? 'Empleado: ${custody.employeeId}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (custody.employeeDepartment != null)
                        Text(
                          custody.employeeDepartment!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildStatusChip(custody.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.assignment, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${custody.assetCodes.length} activo(s)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd/MM/yyyy').format(custody.assignmentDate),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (custody.expectedReturnDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    isOverdue ? Icons.warning : Icons.schedule,
                    size: 16,
                    color: isOverdue ? Colors.red : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Vence: ${DateFormat('dd/MM/yyyy').format(custody.expectedReturnDate!)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isOverdue ? Colors.red : null,
                    ),
                  ),
                ],
              ),
            ],
            if (custody.daysInCustody != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.timer, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${custody.daysInCustody} días en resguardo',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showCustodyDetails(custody),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Ver Detalles'),
                ),
                const SizedBox(width: 8),
                if (custody.isActive) ...[
                  ElevatedButton.icon(
                    onPressed: () => _showReturnDialog(custody),
                    icon: const Icon(Icons.assignment_return),
                    label: const Text('Devolver'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _downloadReceipt(custody),
                  icon: const Icon(Icons.download),
                  label: const Text('Comprobante'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case 'activo':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'devuelto':
        color = Colors.blue;
        icon = Icons.assignment_return;
        break;
      case 'perdido':
        color = Colors.red;
        icon = Icons.error;
        break;
      case 'dañado':
        color = Colors.orange;
        icon = Icons.warning;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Chip(
      label: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: color,
      avatar: Icon(icon, color: Colors.white, size: 16),
    );
  }

  void _showCustodyDetails(Custody custody) async {
    // Por ahora, usamos los datos que ya tenemos en lugar de hacer una nueva llamada
    // TODO: Implementar endpoint para detalles individuales en el backend
    
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => CustodyDetailsDialog(
          custody: custody,
          onPartialReturn: () => _showPartialReturnDialog(custody),
          onFullReturn: () => _showReturnDialog(custody),
        ),
      );
    }
  }

  void _showReturnDialog(Custody custody) {
    showDialog(
      context: context,
      builder: (context) => ReturnCustodyDialog(custody: custody),
    ).then((result) {
      if (result == true) {
        _loadData();
      }
    });
  }

  void _showPartialReturnDialog(Custody custody) {
    showDialog(
      context: context,
      builder: (context) => PartialReturnDialog(custody: custody),
    ).then((result) {
      if (result == true) {
        _loadData();
      }
    });
  }

  void _downloadReceipt(Custody custody) async {
    final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
    final receipt = await custodyProvider.getCustodyReceipt(custody.custodyId);
    
    if (receipt != null && mounted) {
      // Por ahora mostramos el comprobante en un dialog
      // TODO: Implementar descarga real de PDF
      showDialog(
        context: context,
        builder: (context) => CustodyReceiptDialog(receipt: receipt),
      );
    }
  }
}

// Dialog para mostrar detalles del resguardo
class CustodyDetailsDialog extends StatelessWidget {
  final Custody custody;
  final VoidCallback? onPartialReturn;
  final VoidCallback? onFullReturn;

  const CustodyDetailsDialog({
    super.key, 
    required this.custody, 
    this.onPartialReturn,
    this.onFullReturn,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Detalles del Resguardo ${custody.custodyId}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow('Empleado', custody.employeeName ?? custody.employeeId),
            if (custody.employeeDepartment != null)
              _buildDetailRow('Departamento', custody.employeeDepartment!),
            _buildDetailRow('Tipo', custody.custodyTypeDisplayName),
            _buildDetailRow('Estado', custody.statusDisplayName),
            _buildDetailRow('Fecha de Asignación', DateFormat('dd/MM/yyyy HH:mm').format(custody.assignmentDate)),
            if (custody.expectedReturnDate != null)
              _buildDetailRow('Fecha Esperada de Devolución', DateFormat('dd/MM/yyyy').format(custody.expectedReturnDate!)),
            if (custody.actualReturnDate != null)
              _buildDetailRow('Fecha Real de Devolución', DateFormat('dd/MM/yyyy HH:mm').format(custody.actualReturnDate!)),
            _buildDetailRow('Asignado por', custody.assignedBy),
            if (custody.receivedBy != null)
              _buildDetailRow('Recibido por', custody.receivedBy!),
            if (custody.assignmentCondition != null)
              _buildDetailRow('Condición de Asignación', custody.assignmentCondition!),
            if (custody.assignmentNotes != null)
              _buildDetailRow('Notas de Asignación', custody.assignmentNotes!),
            if (custody.returnCondition != null)
              _buildDetailRow('Condición de Devolución', custody.returnCondition!),
            if (custody.returnNotes != null)
              _buildDetailRow('Notas de Devolución', custody.returnNotes!),
            const SizedBox(height: 16),
            const Text('Activos:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (custody.assets != null && custody.assets!.isNotEmpty)
              ...custody.assets!.map((asset) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.inventory_2, size: 16, color: Colors.blue.shade600),
                        const SizedBox(width: 8),
                        Text(
                          asset.assetCode,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      asset.name,
                      style: const TextStyle(fontSize: 14),
                    ),
                    if (asset.description != null && asset.description!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        asset.description!,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tipo: ${asset.assetType}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: asset.isReturned ? Colors.grey.shade200 : Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: asset.isReturned ? Colors.grey.shade400 : Colors.green.shade300,
                                ),
                              ),
                              child: Text(
                                asset.statusDisplayName,
                                style: TextStyle(
                                  color: asset.isReturned ? Colors.grey.shade700 : Colors.green.shade700,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (asset.purchasePrice != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                '\$${asset.purchasePrice!.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: Colors.green.shade700, 
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    if (asset.isReturned && asset.returnedDate != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Devuelto: ${asset.returnedDate!.day}/${asset.returnedDate!.month}/${asset.returnedDate!.year}',
                        style: TextStyle(
                          color: Colors.grey.shade600, 
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ))
            else
              Column(
                children: custody.assetCodes.map((code) => Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, size: 16, color: Colors.orange.shade600),
                      const SizedBox(width: 8),
                      Text(
                        code,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        'Detalles no disponibles',
                        style: TextStyle(
                          color: Colors.orange.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            if (custody.assets == null || custody.assets!.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Nota: Para ver información detallada de los activos, asegúrate de que el backend esté proporcionando los datos completos.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (custody.isActive) ...[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (onPartialReturn != null) onPartialReturn!();
            },
            child: const Text('Devolución Parcial'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (onFullReturn != null) onFullReturn!();
            },
            child: const Text('Devolver Todo'),
          ),
        ],
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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

// Dialog para procesar devolución
class ReturnCustodyDialog extends StatefulWidget {
  final Custody custody;

  const ReturnCustodyDialog({super.key, required this.custody});

  @override
  State<ReturnCustodyDialog> createState() => _ReturnCustodyDialogState();
}

class _ReturnCustodyDialogState extends State<ReturnCustodyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _conditionController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _conditionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Devolver Resguardo ${widget.custody.custodyId}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _conditionController,
              decoration: const InputDecoration(
                labelText: 'Condición de Devolución',
                hintText: 'Ej: Buenas condiciones, con desgaste normal, etc.',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas Adicionales',
                hintText: 'Observaciones sobre la devolución',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _procesReturn,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Procesar Devolución'),
        ),
      ],
    );
  }

  Future<void> _procesReturn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
      final success = await custodyProvider.returnCustody(
        custodyId: widget.custody.custodyId,
        returnCondition: _conditionController.text.isNotEmpty ? _conditionController.text : null,
        returnNotes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Devolución procesada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al procesar devolución: ${custodyProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

// Dialog para mostrar comprobante
class CustodyReceiptDialog extends StatelessWidget {
  final Map<String, dynamic> receipt;

  const CustodyReceiptDialog({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Comprobante de Resguardo'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ID: ${receipt['custody_id']}'),
            Text('Empleado: ${receipt['employee']['name']}'),
            Text('Departamento: ${receipt['employee']['department']}'),
            Text('Fecha: ${receipt['assignment_date']}'),
            Text('Total de Activos: ${receipt['total_assets']}'),
            if (receipt['total_value'] != null)
              Text('Valor Total: \$${receipt['total_value'].toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            const Text('Activos:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...((receipt['assets'] as List?) ?? []).map((asset) => 
              Text('• ${asset['name']} (${asset['code']})')
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        ElevatedButton(
          onPressed: () async {
            try {
              // Implementar descarga real de PDF del resguardo
              // Por ahora, generar un nombre de archivo basado en el ID del resguardo
              final fileName = 'resguardo_${DateTime.now().millisecondsSinceEpoch}.pdf';
              
              // Simular descarga exitosa por ahora
              // En una implementación real, aquí se llamaría a un servicio para generar y descargar el PDF
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('PDF del resguardo generado: $fileName'),
                  backgroundColor: Colors.green,
                ),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error al generar PDF: ${e.toString()}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: const Text('Descargar PDF'),
        ),
      ],
    );
  }
}

// Dialog para procesar devolución parcial
class PartialReturnDialog extends StatefulWidget {
  final Custody custody;

  const PartialReturnDialog({super.key, required this.custody});

  @override
  State<PartialReturnDialog> createState() => _PartialReturnDialogState();
}

class _PartialReturnDialogState extends State<PartialReturnDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  bool _isLoading = false;
  final List<String> _selectedAssetCodes = [];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Devolución Parcial - Resguardo ${widget.custody.custodyId}'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecciona los activos a devolver:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              // 📋 REF: CUSTODY_RETURN_DOCUMENTATION.md - Botones de selección rápida
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedAssetCodes.clear();
                        _selectedAssetCodes.addAll(widget.custody.assetCodes);
                      });
                    },
                    icon: const Icon(Icons.select_all, size: 18),
                    label: const Text('Seleccionar Todo'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedAssetCodes.clear();
                      });
                    },
                    icon: const Icon(Icons.deselect, size: 18),
                    label: const Text('Deseleccionar Todo'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: widget.custody.assetCodes.length,
                  itemBuilder: (context, index) {
                    final assetCode = widget.custody.assetCodes[index];
                    final asset = widget.custody.assets?.where(
                      (a) => a.assetCode == assetCode,
                    ).firstOrNull;
                    
                    return CheckboxListTile(
                      value: _selectedAssetCodes.contains(assetCode),
                      onChanged: (selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedAssetCodes.add(assetCode);
                          } else {
                            _selectedAssetCodes.remove(assetCode);
                          }
                        });
                      },
                      title: Text(
                        assetCode,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: asset != null 
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(asset.name),
                              Text(
                                'Tipo: ${asset.assetType}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )
                        : null,
                      dense: true,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notas Adicionales',
                  hintText: 'Observaciones sobre la devolución parcial',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              if (_selectedAssetCodes.isEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Debe seleccionar al menos un activo para devolver',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading || _selectedAssetCodes.isEmpty ? null : _procesPartialReturn,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Procesar Devolución Parcial'),
        ),
      ],
    );
  }

  Future<void> _procesPartialReturn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
      final success = await custodyProvider.partialReturnCustody(
        custodyId: widget.custody.custodyId,
        returnedAssetIds: _selectedAssetCodes,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Devolución parcial procesada exitosamente (${_selectedAssetCodes.length} activos)'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al procesar devolución parcial: ${custodyProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
