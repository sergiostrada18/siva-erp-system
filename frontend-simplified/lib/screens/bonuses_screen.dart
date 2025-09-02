import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BonusesScreen extends StatefulWidget {
  const BonusesScreen({super.key});

  @override
  State<BonusesScreen> createState() => _BonusesScreenState();
}

class _BonusesScreenState extends State<BonusesScreen> {
  final List<Map<String, dynamic>> _bonuses = [
    {
      'id': 1,
      'employeeId': 1,
      'employeeName': 'Juan Pérez',
      'type': 'performance',
      'typeName': 'Bonificación por Desempeño',
      'amount': 5000.0,
      'date': '2024-01-15',
      'reason': 'Excelente desempeño en el proyecto Alpha',
      'status': 'approved',
      'approvedBy': 'María García',
    },
    {
      'id': 2,
      'employeeId': 2,
      'employeeName': 'Ana Rodríguez',
      'type': 'productivity',
      'typeName': 'Bonificación por Productividad',
      'amount': 3000.0,
      'date': '2024-01-10',
      'reason': 'Superó las metas del trimestre',
      'status': 'pending',
      'approvedBy': null,
    },
    {
      'id': 3,
      'employeeId': 3,
      'employeeName': 'Carlos López',
      'type': 'attendance',
      'typeName': 'Bonificación por Asistencia',
      'amount': 1500.0,
      'date': '2024-01-05',
      'reason': 'Asistencia perfecta en diciembre',
      'status': 'paid',
      'approvedBy': 'María García',
    },
  ];

  bool _showAddDialog = false;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String _selectedEmployee = '';
  String _selectedType = 'performance';

  @override
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/dashboard/hr'),
                ),
                const SizedBox(width: 8),
                Icon(Icons.star, size: 32, color: Colors.amber.shade700),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonificaciones',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade700,
                        ),
                      ),
                      Text(
                        'Gestión de bonificaciones por desempeño y productividad',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showAddDialog = true;
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva Bonificación'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Estadísticas
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Bonificaciones',
                    '\$${_bonuses.fold<double>(0, (sum, bonus) => sum + bonus['amount']).toStringAsFixed(2)}',
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Bonificaciones Pendientes',
                    '${_bonuses.where((b) => b['status'] == 'pending').length}',
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Bonificaciones Pagadas',
                    '${_bonuses.where((b) => b['status'] == 'paid').length}',
                    Icons.check_circle,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Lista de bonificaciones
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Registro de Bonificaciones',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Empleado')),
                        DataColumn(label: Text('Tipo')),
                        DataColumn(label: Text('Monto')),
                        DataColumn(label: Text('Fecha')),
                        DataColumn(label: Text('Motivo')),
                        DataColumn(label: Text('Estado')),
                        DataColumn(label: Text('Acciones')),
                      ],
                      rows: _bonuses.map((bonus) => _buildBonusRow(bonus)).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Dialog para agregar bonificación
            if (_showAddDialog) _buildAddBonusDialog(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _buildBonusRow(Map<String, dynamic> bonus) {
    return DataRow(
      cells: [
        DataCell(Text(bonus['employeeName'])),
        DataCell(Text(bonus['typeName'])),
        DataCell(Text('\$${bonus['amount'].toStringAsFixed(2)}')),
        DataCell(Text(bonus['date'])),
        DataCell(
          SizedBox(
            width: 200,
            child: Text(
              bonus['reason'],
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(_buildStatusChip(bonus['status'])),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bonus['status'] == 'pending')
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => _approveBonus(bonus['id']),
                  tooltip: 'Aprobar',
                ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _editBonus(bonus),
                tooltip: 'Editar',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteBonus(bonus['id']),
                tooltip: 'Eliminar',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    
    switch (status) {
      case 'pending':
        color = Colors.orange;
        label = 'Pendiente';
        break;
      case 'approved':
        color = Colors.blue;
        label = 'Aprobada';
        break;
      case 'paid':
        color = Colors.green;
        label = 'Pagada';
        break;
      default:
        color = Colors.grey;
        label = 'Desconocido';
    }

    return Chip(
      label: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
    );
  }

  Widget _buildAddBonusDialog() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(32),
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nueva Bonificación',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Selector de empleado
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Empleado',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedEmployee.isEmpty ? null : _selectedEmployee,
                    items: const [
                      DropdownMenuItem(value: '1', child: Text('Juan Pérez')),
                      DropdownMenuItem(value: '2', child: Text('Ana Rodríguez')),
                      DropdownMenuItem(value: '3', child: Text('Carlos López')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedEmployee = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Tipo de bonificación
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Bonificación',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedType,
                    items: const [
                      DropdownMenuItem(value: 'performance', child: Text('Por Desempeño')),
                      DropdownMenuItem(value: 'productivity', child: Text('Por Productividad')),
                      DropdownMenuItem(value: 'attendance', child: Text('Por Asistencia')),
                      DropdownMenuItem(value: 'achievement', child: Text('Por Logros')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value ?? 'performance';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Monto
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Monto (\$)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // Motivo
                  TextFormField(
                    controller: _reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Motivo',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Botones
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _showAddDialog = false;
                            _amountController.clear();
                            _reasonController.clear();
                            _selectedEmployee = '';
                            _selectedType = 'performance';
                          });
                        },
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addBonus,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade700,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Crear Bonificación'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _addBonus() {
    if (_selectedEmployee.isEmpty || 
        _amountController.text.isEmpty || 
        _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor complete todos los campos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Aquí se integraría con el backend
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bonificación creada exitosamente'),
        backgroundColor: Colors.green,
      ),
    );

    setState(() {
      _showAddDialog = false;
      _amountController.clear();
      _reasonController.clear();
      _selectedEmployee = '';
      _selectedType = 'performance';
    });
  }

  void _approveBonus(int bonusId) {
    setState(() {
      final index = _bonuses.indexWhere((bonus) => bonus['id'] == bonusId);
      if (index != -1) {
        _bonuses[index]['status'] = 'approved';
        _bonuses[index]['approvedBy'] = 'Usuario Actual';
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bonificación aprobada'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editBonus(Map<String, dynamic> bonus) {
    // Implementar edición de bonificación
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de edición en desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _deleteBonus(int bonusId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Está seguro de que desea eliminar esta bonificación?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _bonuses.removeWhere((bonus) => bonus['id'] == bonusId);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bonificación eliminada'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}
