import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/attendance_provider.dart';
import '../providers/employee_provider.dart';
import '../models/attendance.dart';
import '../models/employee.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    
    employeeProvider.fetchEmployees();
    attendanceProvider.fetchAttendance(
      startDate: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      endDate: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 23, 59, 59),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Header mejorado con navegación
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade700.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.access_time, size: 24, color: Colors.indigo.shade700),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Control de Asistencia',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gestión de asistencia, faltas y justificaciones del personal',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Actualizar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => context.go('/dashboard/hr'),
                  icon: const Icon(Icons.people),
                  label: const Text('Ver RRHH'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Date picker and stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Column(
              children: [
                // Date picker
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text(_formatDate(_selectedDate)),
                              const Spacer(),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                        });
                        _loadData();
                      },
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedDate = _selectedDate.add(const Duration(days: 1));
                        });
                        _loadData();
                      },
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Stats
                Consumer<AttendanceProvider>(
                  builder: (context, attendanceProvider, child) {
                    final stats = attendanceProvider.getAttendanceStats();
                    return Row(
                      children: [
                        Expanded(child: _buildStatCard('Presentes', stats['present'] ?? 0, Colors.green)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard('Ausentes', stats['absent'] ?? 0, Colors.red)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard('Tardanzas', stats['late'] ?? 0, Colors.orange)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard('Permisos', stats['onLeave'] ?? 0, Colors.blue)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Tabs
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Registrar', icon: Icon(Icons.add_circle_outline)),
                Tab(text: 'Historial', icon: Icon(Icons.history)),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecordTab(),
                _buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordTab() {
    return Consumer2<EmployeeProvider, AttendanceProvider>(
      builder: (context, employeeProvider, attendanceProvider, child) {
        if (employeeProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (employeeProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${employeeProvider.error}'),
                ElevatedButton(
                  onPressed: () => employeeProvider.fetchEmployees(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final employees = employeeProvider.employees;
        final todayAttendances = attendanceProvider.getAttendanceForDate(_selectedDate);

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: employees.length,
          itemBuilder: (context, index) {
            final employee = employees[index];
            final attendance = todayAttendances
                .where((a) => a.employeeId == employee.id)
                .isNotEmpty
                ? todayAttendances.firstWhere((a) => a.employeeId == employee.id)
                : null;

            return EmployeeAttendanceCard(
              employee: employee,
              attendance: attendance,
              date: _selectedDate,
              onStatusChanged: (status, notes) => _recordAttendance(employee.id, status, notes),
            );
          },
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<AttendanceProvider>(
      builder: (context, attendanceProvider, child) {
        if (attendanceProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (attendanceProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${attendanceProvider.error}'),
                ElevatedButton(
                  onPressed: () => _loadData(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final attendances = attendanceProvider.getAttendanceForDate(_selectedDate);

        if (attendances.isEmpty) {
          return const Center(
            child: Text('No hay registros de asistencia para esta fecha'),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: attendances.length,
            itemBuilder: (context, index) {
              final attendance = attendances[index];
              return AttendanceHistoryCard(attendance: attendance);
            },
          ),
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
      _loadData();
    }
  }

  Future<void> _recordAttendance(String employeeId, String status, String? notes) async {
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final success = await attendanceProvider.recordAttendance(employeeId, status, notes: notes);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Asistencia registrada exitosamente')),
      );
      _loadData();
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${date.day} de ${months[date.month - 1]} ${date.year}';
  }
}

class EmployeeAttendanceCard extends StatelessWidget {
  final Employee employee;
  final Attendance? attendance;
  final DateTime date;
  final Function(String status, String? notes) onStatusChanged;

  const EmployeeAttendanceCard({
    super.key,
    required this.employee,
    this.attendance,
    required this.date,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              child: Text(
                employee.fullName.split(' ')
                    .map((name) => name.isNotEmpty ? name[0] : '')
                    .take(2)
                    .join()
                    .toUpperCase(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    employee.position,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (attendance != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(attendance!.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  attendance!.statusText,
                  style: TextStyle(
                    color: _getStatusColor(attendance!.status),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else
              DropdownButton<String>(
                hint: const Text('Marcar'),
                items: const [
                  DropdownMenuItem(value: 'presente', child: Text('Presente')),
                  DropdownMenuItem(value: 'ausente', child: Text('Ausente')),
                  DropdownMenuItem(value: 'tardanza', child: Text('Tardanza')),
                  DropdownMenuItem(value: 'permiso', child: Text('Permiso')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onStatusChanged(value, null);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'presente':
        return Colors.green;
      case 'ausente':
        return Colors.red;
      case 'tardanza':
        return Colors.orange;
      case 'permiso':
      case 'vacaciones':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}

class AttendanceHistoryCard extends StatelessWidget {
  final Attendance attendance;

  const AttendanceHistoryCard({
    super.key,
    required this.attendance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(attendance.status).withValues(alpha: 0.1),
          child: Icon(
            _getStatusIcon(attendance.status),
            color: _getStatusColor(attendance.status),
          ),
        ),
        title: Text(attendance.employeeName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Estado: ${attendance.statusText}'),
            if (attendance.checkIn != null)
              Text('Entrada: ${_formatTime(attendance.checkIn!)}'),
            if (attendance.checkOut != null)
              Text('Salida: ${_formatTime(attendance.checkOut!)}'),
            if (attendance.workedHours != null)
              Text('Horas trabajadas: ${attendance.workedHoursText}'),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(attendance.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            attendance.statusText,
            style: TextStyle(
              color: _getStatusColor(attendance.status),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'presente':
        return Colors.green;
      case 'ausente':
        return Colors.red;
      case 'tardanza':
        return Colors.orange;
      case 'permiso':
      case 'vacaciones':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'presente':
        return Icons.check_circle;
      case 'ausente':
        return Icons.cancel;
      case 'tardanza':
        return Icons.access_time;
      case 'permiso':
      case 'vacaciones':
        return Icons.event;
      default:
        return Icons.help;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
