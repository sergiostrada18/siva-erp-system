import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/employee_provider.dart';
import '../models/employee.dart';

class WeeklyPayrollScreen extends StatefulWidget {
  const WeeklyPayrollScreen({super.key});

  @override
  State<WeeklyPayrollScreen> createState() => _WeeklyPayrollScreenState();
}

class _WeeklyPayrollScreenState extends State<WeeklyPayrollScreen> {
  DateTime _selectedWeek = DateTime.now();
  bool _isLoading = false;
  List<Employee> _employees = [];
  Map<String, WeeklyPayrollData> _payrollData = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      await employeeProvider.fetchEmployees();
      _employees = employeeProvider.employees;
      _initializePayrollData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar empleados: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _initializePayrollData() {
    _payrollData.clear();
    for (final employee in _employees) {
      _payrollData[employee.id] = WeeklyPayrollData(
        employeeId: employee.id,
        employeeName: employee.fullName,
        regularHours: 40.0,
        overtimeHours: 0.0,
        sickDays: 0,
        vacationDays: 0,
        absences: 0,
        bonuses: 0.0,
        deductions: 0.0,
        advances: 0.0,
        loans: 0.0,
      );
    }
    setState(() {});
  }

  DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }

  DateTime _getWeekEnd(DateTime date) {
    final weekStart = _getWeekStart(date);
    return weekStart.add(const Duration(days: 6));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(),
          _buildSummaryCards(),
          _buildWeekSelector(),
          _buildControlPanel(),
          Expanded(child: _buildPayrollTable()),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    // Calcular totales
    final totalEmployees = _employees.length;
    final totalGrossPay = _payrollData.values.fold<double>(0, (sum, data) {
      final employee = _employees.firstWhere((e) => e.id == data.employeeId);
      return sum + _calculateEmployeeTotal(data, employee);
    });
    final totalDeductions = _payrollData.values.fold<double>(0, (sum, data) {
      final employee = _employees.firstWhere((e) => e.id == data.employeeId);
      final grossPay = _calculateEmployeeTotal(data, employee);
      return sum + (grossPay * 0.1475); // ISSS + AFP (3% + 7.25% + Renta aprox 7.25%)
    });
    final totalNetPay = totalGrossPay - totalDeductions;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              title: 'Total Empleados',
              value: totalEmployees.toString(),
              icon: Icons.people,
              color: const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryCard(
              title: 'Pago Bruto',
              value: '\$${totalGrossPay.toStringAsFixed(2)}',
              icon: Icons.attach_money,
              color: const Color(0xFF10B981),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryCard(
              title: 'Deducciones',
              value: '\$${totalDeductions.toStringAsFixed(2)}',
              icon: Icons.remove_circle_outline,
              color: const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryCard(
              title: 'Pago Neto',
              value: '\$${totalNetPay.toStringAsFixed(2)}',
              icon: Icons.account_balance_wallet,
              color: const Color(0xFF8B5CF6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nómina Semanal',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Captura de incidencias y cálculo de nómina por semana',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _calculateAllPayroll,
            icon: const Icon(Icons.calculate),
            label: const Text('Calcular Todo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _exportPayroll,
            icon: const Icon(Icons.download),
            label: const Text('Exportar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector() {
    final weekStart = _getWeekStart(_selectedWeek);
    final weekEnd = _getWeekEnd(_selectedWeek);
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          const Text(
            'Semana:',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () {
              setState(() {
                _selectedWeek = _selectedWeek.subtract(const Duration(days: 7));
              });
            },
            icon: const Icon(Icons.chevron_left),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${dateFormat.format(weekStart)} - ${dateFormat.format(weekEnd)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _selectedWeek = _selectedWeek.add(const Duration(days: 7));
              });
            },
            icon: const Icon(Icons.chevron_right),
          ),
          const Spacer(),
          Chip(
            label: Text('${_employees.length} empleados'),
            backgroundColor: Colors.blue.shade100,
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Row(
        children: [
          ElevatedButton.icon(
            onPressed: _loadFromTemplate,
            icon: const Icon(Icons.content_copy, size: 16),
            label: const Text('Cargar Plantilla'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _clearAll,
            icon: const Icon(Icons.clear_all, size: 16),
            label: const Text('Limpiar Todo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _saveAsDraft,
            icon: const Icon(Icons.save, size: 16),
            label: const Text('Guardar Borrador'),
          ),
          const Spacer(),
          Text(
            'Total Nómina: \$${_calculateTotalPayroll().toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollTable() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: _employees.map((employee) => _buildEmployeeRow(employee)).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(width: 150, child: Text('Empleado', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 80, child: Text('Horas Reg.', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 80, child: Text('Horas Extra', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 70, child: Text('Faltas', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 70, child: Text('Vacac.', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 70, child: Text('Incap.', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 90, child: Text('Bonificac.', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 90, child: Text('Descuentos', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 80, child: Text('Anticipos', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 80, child: Text('Préstamos', style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 100, child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildEmployeeRow(Employee employee) {
    final payrollData = _payrollData[employee.id]!;
    final total = _calculateEmployeeTotal(payrollData, employee);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  employee.employeeId,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          SizedBox(width: 80, child: _buildNumberField(payrollData, 'regularHours')),
          SizedBox(width: 80, child: _buildNumberField(payrollData, 'overtimeHours')),
          SizedBox(width: 70, child: _buildNumberField(payrollData, 'absences')),
          SizedBox(width: 70, child: _buildNumberField(payrollData, 'vacationDays')),
          SizedBox(width: 70, child: _buildNumberField(payrollData, 'sickDays')),
          SizedBox(width: 90, child: _buildNumberField(payrollData, 'bonuses')),
          SizedBox(width: 90, child: _buildNumberField(payrollData, 'deductions')),
          SizedBox(width: 80, child: _buildNumberField(payrollData, 'advances')),
          SizedBox(width: 80, child: _buildNumberField(payrollData, 'loans')),
          SizedBox(
            width: 100,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField(WeeklyPayrollData payrollData, String field) {
    dynamic value = _getFieldValue(payrollData, field);
    
    return SizedBox(
      height: 35,
      child: TextFormField(
        initialValue: value.toString(),
        keyboardType: field.contains('Hours') || field.contains('bonuses') || field.contains('deductions') || field.contains('advances') || field.contains('loans')
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        ],
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
        style: const TextStyle(fontSize: 12),
        onChanged: (newValue) {
          _setFieldValue(payrollData, field, newValue);
        },
      ),
    );
  }

  dynamic _getFieldValue(WeeklyPayrollData data, String field) {
    switch (field) {
      case 'regularHours': return data.regularHours;
      case 'overtimeHours': return data.overtimeHours;
      case 'absences': return data.absences;
      case 'vacationDays': return data.vacationDays;
      case 'sickDays': return data.sickDays;
      case 'bonuses': return data.bonuses;
      case 'deductions': return data.deductions;
      case 'advances': return data.advances;
      case 'loans': return data.loans;
      default: return 0;
    }
  }

  void _setFieldValue(WeeklyPayrollData data, String field, String value) {
    final numValue = double.tryParse(value) ?? 0.0;
    final intValue = int.tryParse(value) ?? 0;
    
    setState(() {
      switch (field) {
        case 'regularHours': data.regularHours = numValue; break;
        case 'overtimeHours': data.overtimeHours = numValue; break;
        case 'absences': data.absences = intValue; break;
        case 'vacationDays': data.vacationDays = intValue; break;
        case 'sickDays': data.sickDays = intValue; break;
        case 'bonuses': data.bonuses = numValue; break;
        case 'deductions': data.deductions = numValue; break;
        case 'advances': data.advances = numValue; break;
        case 'loans': data.loans = numValue; break;
      }
    });
  }

  double _calculateEmployeeTotal(WeeklyPayrollData data, Employee employee) {
    // Salario base por hora (asumiendo salario mensual / 160 horas)
    final hourlyRate = employee.salary / 160;
    
    // Cálculo de pago regular
    final regularPay = data.regularHours * hourlyRate;
    
    // Horas extra (1.5x)
    final overtimePay = data.overtimeHours * hourlyRate * 1.5;
    
    // Descuentos por faltas
    final absenceDeduction = data.absences * hourlyRate * 8; // 8 horas por día
    
    // Total bruto
    final grossPay = regularPay + overtimePay + data.bonuses;
    
    // Total descuentos
    final totalDeductions = data.deductions + data.advances + data.loans + absenceDeduction;
    
    // Pago neto
    return grossPay - totalDeductions;
  }

  double _calculateTotalPayroll() {
    double total = 0.0;
    for (final employee in _employees) {
      final payrollData = _payrollData[employee.id]!;
      total += _calculateEmployeeTotal(payrollData, employee);
    }
    return total;
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Resumen: ${_employees.length} empleados procesados',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _processPayroll,
            icon: const Icon(Icons.check),
            label: const Text('Procesar Nómina'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _calculateAllPayroll() {
    // Lógica para recalcular automáticamente
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calculando nómina para todos los empleados...')),
    );
  }

  void _exportPayroll() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exportando datos de nómina...')),
    );
  }

  void _loadFromTemplate() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cargando plantilla de nómina...')),
    );
  }

// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Está seguro de que desea limpiar todos los datos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializePayrollData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Datos limpiados')),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _saveAsDraft() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guardando borrador...')),
    );
  }

  void _processPayroll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Procesar Nómina'),
        content: const Text('¿Está seguro de que desea procesar la nómina? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nómina procesada exitosamente')),
              );
            },
            child: const Text('Procesar'),
          ),
        ],
      ),
    );
  }
}

class WeeklyPayrollData {
  final String employeeId;
  final String employeeName;
  double regularHours;
  double overtimeHours;
  int sickDays;
  int vacationDays;
  int absences;
  double bonuses;
  double deductions;
  double advances;
  double loans;

  WeeklyPayrollData({
    required this.employeeId,
    required this.employeeName,
    required this.regularHours,
    required this.overtimeHours,
    required this.sickDays,
    required this.vacationDays,
    required this.absences,
    required this.bonuses,
    required this.deductions,
    required this.advances,
    required this.loans,
  });
}
