import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OvertimeScreen extends StatefulWidget {
  const OvertimeScreen({super.key});

  @override
  State<OvertimeScreen> createState() => _OvertimeScreenState();
}

class _OvertimeScreenState extends State<OvertimeScreen> {
  final List<Map<String, dynamic>> _overtimeRecords = [
    {
      'id': 1,
      'employeeId': 1,
      'employeeName': 'Juan Pérez',
      'date': '2024-01-15',
      'startTime': '18:00',
      'endTime': '21:00',
      'hours': 3.0,
      'reason': 'Finalización de proyecto urgente',
      'status': 'approved',
      'approvedBy': 'María García',
      'rate': 25.0, // USD por hora
    },
    {
      'id': 2,
      'employeeId': 2,
      'employeeName': 'Ana Rodríguez',
      'date': '2024-01-14',
      'startTime': '17:30',
      'endTime': '19:30',
      'hours': 2.0,
      'reason': 'Atención de emergencia del sistema',
      'status': 'pending',
      'approvedBy': null,
      'rate': 30.0,
    },
    {
      'id': 3,
      'employeeId': 3,
      'employeeName': 'Carlos López',
      'date': '2024-01-13',
      'startTime': '19:00',
      'endTime': '23:00',
      'hours': 4.0,
      'reason': 'Mantenimiento de servidores',
      'status': 'paid',
      'approvedBy': 'María García',
      'rate': 22.0,
    },
  ];

  bool _showAddDialog = false;
  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  String _selectedEmployee = '';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();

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
                Icon(Icons.schedule, size: 32, color: Colors.purple.shade700),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Horas Extras',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade700,
                        ),
                      ),
                      Text(
                        'Registro y gestión de horas extras trabajadas',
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
                  label: const Text('Registrar Horas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple.shade700,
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
                    'Total Horas Este Mes',
                    '${_overtimeRecords.fold<double>(0, (sum, record) => sum + record['hours']).toStringAsFixed(1)}h',
                    Icons.timer,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Monto a Pagar',
                    '\$${_overtimeRecords.fold<double>(0, (sum, record) => sum + (record['hours'] * record['rate'])).toStringAsFixed(2)}',
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Pendientes Aprobación',
                    '${_overtimeRecords.where((r) => r['status'] == 'pending').length}',
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Horas Pagadas',
                    '${_overtimeRecords.where((r) => r['status'] == 'paid').fold<double>(0, (sum, record) => sum + record['hours']).toStringAsFixed(1)}h',
                    Icons.check_circle,
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Lista de registros de horas extras
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Text(
                          'Registro de Horas Extras',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        // Filtros
                        DropdownButton<String>(
                          value: 'todos',
                          items: const [
                            DropdownMenuItem(value: 'todos', child: Text('Todos')),
                            DropdownMenuItem(value: 'pending', child: Text('Pendientes')),
                            DropdownMenuItem(value: 'approved', child: Text('Aprobadas')),
                            DropdownMenuItem(value: 'paid', child: Text('Pagadas')),
                          ],
                          onChanged: (value) {
                            // Implementar filtro
                          },
                        ),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Empleado')),
                        DataColumn(label: Text('Fecha')),
                        DataColumn(label: Text('Horario')),
                        DataColumn(label: Text('Horas')),
                        DataColumn(label: Text('Tarifa/Hora')),
                        DataColumn(label: Text('Total')),
                        DataColumn(label: Text('Motivo')),
                        DataColumn(label: Text('Estado')),
                        DataColumn(label: Text('Acciones')),
                      ],
                      rows: _overtimeRecords.map((record) => _buildOvertimeRow(record)).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Dialog para agregar horas extras
            if (_showAddDialog) _buildAddOvertimeDialog(),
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

  DataRow _buildOvertimeRow(Map<String, dynamic> record) {
    final total = record['hours'] * record['rate'];
    
    return DataRow(
      cells: [
        DataCell(Text(record['employeeName'])),
        DataCell(Text(record['date'])),
        DataCell(Text('${record['startTime']} - ${record['endTime']}')),
        DataCell(Text('${record['hours'].toStringAsFixed(1)}h')),
        DataCell(Text('\$${record['rate'].toStringAsFixed(2)}')),
        DataCell(Text('\$${total.toStringAsFixed(2)}')),
        DataCell(
          SizedBox(
            width: 200,
            child: Text(
              record['reason'],
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(_buildStatusChip(record['status'])),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (record['status'] == 'pending')
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => _approveOvertime(record['id']),
                  tooltip: 'Aprobar',
                ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _editOvertime(record),
                tooltip: 'Editar',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteOvertime(record['id']),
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

  Widget _buildAddOvertimeDialog() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(32),
            child: Container(
              width: 600,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registrar Horas Extras',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      // Selector de empleado
                      Expanded(
                        child: DropdownButtonFormField<String>(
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
                      ),
                      const SizedBox(width: 16),
                      // Selector de fecha
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 30)),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() {
                                _selectedDate = date;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Fecha',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      // Hora de inicio
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _startTime,
                            );
                            if (time != null) {
                              setState(() {
                                _startTime = time;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Hora de inicio',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            child: Text(_startTime.format(context)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Hora de fin
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _endTime,
                            );
                            if (time != null) {
                              setState(() {
                                _endTime = time;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Hora de fin',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.access_time),
                            ),
                            child: Text(_endTime.format(context)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Horas totales
                      Expanded(
                        child: TextFormField(
                          controller: _hoursController,
                          decoration: const InputDecoration(
                            labelText: 'Horas totales',
                            border: OutlineInputBorder(),
                            suffixText: 'hrs',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      // Tarifa por hora
                      Expanded(
                        child: TextFormField(
                          controller: _rateController,
                          decoration: const InputDecoration(
                            labelText: 'Tarifa por hora (\$)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Total calculado
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total a pagar:', style: TextStyle(fontSize: 12)),
                              Text(
                                '\$${_calculateTotal()}',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Motivo
                  TextFormField(
                    controller: _reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Motivo/Justificación',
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
                            _clearForm();
                          });
                        },
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addOvertime,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade700,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Registrar Horas'),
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

  String _calculateTotal() {
    final hours = double.tryParse(_hoursController.text) ?? 0.0;
    final rate = double.tryParse(_rateController.text) ?? 0.0;
    return (hours * rate).toStringAsFixed(2);
  }

  void _clearForm() {
    _hoursController.clear();
    _reasonController.clear();
    _rateController.clear();
    _selectedEmployee = '';
    _selectedDate = DateTime.now();
    _startTime = TimeOfDay.now();
    _endTime = TimeOfDay.now();
  }

  void _addOvertime() {
    if (_selectedEmployee.isEmpty || 
        _hoursController.text.isEmpty || 
        _rateController.text.isEmpty ||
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
        content: Text('Horas extras registradas exitosamente'),
        backgroundColor: Colors.green,
      ),
    );

    setState(() {
      _showAddDialog = false;
      _clearForm();
    });
  }

  void _approveOvertime(int recordId) {
    setState(() {
      final index = _overtimeRecords.indexWhere((record) => record['id'] == recordId);
      if (index != -1) {
        _overtimeRecords[index]['status'] = 'approved';
        _overtimeRecords[index]['approvedBy'] = 'Usuario Actual';
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Horas extras aprobadas'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editOvertime(Map<String, dynamic> record) {
    // Implementar edición de horas extras
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de edición en desarrollo'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _deleteOvertime(int recordId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Está seguro de que desea eliminar este registro de horas extras?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _overtimeRecords.removeWhere((record) => record['id'] == recordId);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Registro eliminado'),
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
    _hoursController.dispose();
    _reasonController.dispose();
    _rateController.dispose();
    super.dispose();
  }
}
