import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/employee_provider.dart';
import '../providers/bonus_provider.dart';
import '../providers/overtime_provider.dart';
import '../models/employee.dart';
import '../models/bonus.dart';
import '../models/overtime.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  DateTime _selectedWeek = DateTime.now();
  bool _isLoading = false;
  List<Employee> _employees = [];
  Map<String, PayrollCalculation> _payrollCalculations = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final bonusProvider = Provider.of<BonusProvider>(context, listen: false);
      final overtimeProvider = Provider.of<OvertimeProvider>(context, listen: false);
      
      // Cargar datos en paralelo
      await Future.wait([
        employeeProvider.fetchEmployees(),
        bonusProvider.fetchBonuses(),
        overtimeProvider.fetchOvertimeRecords(),
      ]);
      
      _employees = employeeProvider.employees;
      _calculatePayroll();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _calculatePayroll() {
    _payrollCalculations.clear();
    final bonusProvider = Provider.of<BonusProvider>(context, listen: false);
    final overtimeProvider = Provider.of<OvertimeProvider>(context, listen: false);
    
    for (final employee in _employees) {
      // Obtener bonificaciones del empleado para la semana
      final employeeBonuses = bonusProvider.bonuses
          .where((bonus) => bonus.employeeId == employee.id && 
                          _isDateInSelectedWeek(bonus.date))
          .toList();
      
      // Obtener horas extras del empleado para la semana
      final employeeOvertime = overtimeProvider.overtimeRecords
          .where((overtime) => overtime.employeeId == employee.id && 
                              _isDateInSelectedWeek(overtime.date))
          .toList();
      
      _payrollCalculations[employee.employeeId] = PayrollCalculation.fromEmployee(
        employee,
        bonuses: employeeBonuses,
        overtimeRecords: employeeOvertime,
        weekStart: _getWeekStart(),
        weekEnd: _getWeekEnd(),
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildModernHeader(),
          _buildWeekSelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildPayrollList(),
          ),
        ],
      ),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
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
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payment,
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
                  'Nómina Semanal',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gestión de pagos, deducciones y bonificaciones',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _processPayroll,
            icon: const Icon(Icons.calculate, size: 20),
            label: const Text('Procesar Nómina'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedWeek = _selectedWeek.subtract(const Duration(days: 7));
                  });
                  _calculatePayroll();
                },
                icon: const Icon(Icons.arrow_back_ios),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Semana del',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    DateFormat('dd/MM/yyyy').format(_getWeekStart()),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedWeek = _selectedWeek.add(const Duration(days: 7));
                  });
                  _calculatePayroll();
                },
                icon: const Icon(Icons.arrow_forward_ios),
              ),
            ],
          ),
          // Resumen de nómina
          Row(
            children: [
              _buildSummaryCard('Total a Pagar', _getTotalPayable(), Colors.green),
              const SizedBox(width: 16),
              _buildSummaryCard('Total Deducciones', _getTotalDeductions(), Colors.red),
              const SizedBox(width: 16),
              _buildSummaryCard('Total Bonificaciones', _getTotalBonuses(), Colors.blue),
              const SizedBox(width: 16),
              _buildSummaryCard('Empleados', '${_employees.length}', Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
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
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollList() {
    if (_employees.isEmpty) {
      return const Center(
        child: Text('No hay empleados para procesar'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _employees.length,
      itemBuilder: (context, index) {
        final employee = _employees[index];
        final calculation = _payrollCalculations[employee.employeeId]!;
        return _buildPayrollCard(employee, calculation);
      },
    );
  }

  Widget _buildPayrollCard(Employee employee, PayrollCalculation calculation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            employee.fullName.split(' ').map((n) => n[0]).take(2).join(),
            style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          employee.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Text('ID: ${employee.employeeId}'),
            const SizedBox(width: 16),
            Text('Puesto: ${employee.position}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${calculation.netPay.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const Text(
              'Neto a pagar',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildPayrollDetailRow('Salario Base', calculation.baseSalary),
                _buildPayrollDetailRow('Horas Extras', calculation.overtimePay, color: Colors.blue),
                _buildPayrollDetailRow('Bonificaciones', calculation.bonuses, color: Colors.green),
                const Divider(),
                _buildPayrollDetailRow('Deducciones ISSS', calculation.isssDeduction, color: Colors.red),
                _buildPayrollDetailRow('Deducciones AFP', calculation.afpDeduction, color: Colors.red),
                _buildPayrollDetailRow('Renta', calculation.taxDeduction, color: Colors.red),
                _buildPayrollDetailRow('Préstamos', calculation.loanDeduction, color: Colors.red),
                _buildPayrollDetailRow('Faltas', calculation.absenceDeduction, color: Colors.red),
                const Divider(thickness: 2),
                _buildPayrollDetailRow('TOTAL NETO', calculation.netPay, 
                  isTotal: true, color: Colors.green),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editPayroll(employee, calculation),
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _generatePaystub(employee, calculation),
                        icon: const Icon(Icons.receipt),
                        label: const Text('Boleta'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollDetailRow(String label, double amount, {bool isTotal = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  DateTime _getWeekStart([DateTime? date]) {
    final targetDate = date ?? _selectedWeek;
    final weekday = targetDate.weekday;
    return targetDate.subtract(Duration(days: weekday - 1));
  }

  DateTime _getWeekEnd([DateTime? date]) {
    final weekStart = _getWeekStart(date);
    return weekStart.add(const Duration(days: 6));
  }

  bool _isDateInSelectedWeek(DateTime date) {
    final weekStart = _getWeekStart();
    final weekEnd = _getWeekEnd();
    return date.isAfter(weekStart.subtract(const Duration(days: 1))) && 
           date.isBefore(weekEnd.add(const Duration(days: 1)));
  }

  String _getTotalPayable() {
    final total = _payrollCalculations.values.fold(0.0, (sum, calc) => sum + calc.netPay);
    return '\$${total.toStringAsFixed(2)}';
  }

  String _getTotalDeductions() {
    final total = _payrollCalculations.values.fold(0.0, (sum, calc) => sum + calc.totalDeductions);
    return '\$${total.toStringAsFixed(2)}';
  }

  String _getTotalBonuses() {
    final total = _payrollCalculations.values.fold(0.0, (sum, calc) => sum + calc.bonuses);
    return '\$${total.toStringAsFixed(2)}';
  }

  void _editPayroll(Employee employee, PayrollCalculation calculation) {
    showDialog(
      context: context,
      builder: (context) => PayrollEditDialog(
        employee: employee,
        calculation: calculation,
        onSave: (updatedCalculation) {
          setState(() {
            _payrollCalculations[employee.employeeId] = updatedCalculation;
          });
        },
      ),
    );
  }

  void _generatePaystub(Employee employee, PayrollCalculation calculation) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Generando boleta de pago para ${employee.fullName}'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _processPayroll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Procesar Nómina'),
        content: Text(
          '¿Confirmar el procesamiento de la nómina para la semana del ${DateFormat('dd/MM/yyyy').format(_getWeekStart())}?\n\n'
          'Total a pagar: ${_getTotalPayable()}\n'
          'Empleados: ${_employees.length}'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Nómina procesada exitosamente'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Procesar'),
          ),
        ],
      ),
    );
  }
}

class PayrollCalculation {
  double baseSalary;
  double overtimePay;
  double bonuses;
  double isssDeduction;
  double afpDeduction;
  double taxDeduction;
  double loanDeduction;
  double absenceDeduction;

  PayrollCalculation({
    required this.baseSalary,
    this.overtimePay = 0,
    this.bonuses = 0,
    this.isssDeduction = 0,
    this.afpDeduction = 0,
    this.taxDeduction = 0,
    this.loanDeduction = 0,
    this.absenceDeduction = 0,
  });

  factory PayrollCalculation.fromEmployee(
    Employee employee, {
    List<Bonus>? bonuses,
    List<OvertimeRecord>? overtimeRecords,
    DateTime? weekStart,
    DateTime? weekEnd,
  }) {
    final weeklySalary = employee.salary / 4; // Asumiendo salario mensual
    final isss = weeklySalary * 0.03; // 3% ISSS
    final afp = weeklySalary * 0.0725; // 7.25% AFP
    final tax = weeklySalary > 472 ? (weeklySalary - 472) * 0.1 : 0.0; // Renta básica

    // Calcular bonificaciones
    final totalBonuses = bonuses?.where((b) => b.status == BonusStatus.approved || b.status == BonusStatus.paid)
        .fold<double>(0, (sum, bonus) => sum + bonus.amount) ?? 0.0;

    // Calcular pago por horas extras
    final totalOvertimePay = overtimeRecords?.where((o) => o.status == OvertimeStatus.approved || o.status == OvertimeStatus.paid)
        .fold<double>(0, (sum, overtime) => sum + overtime.totalPayment) ?? 0.0;

    return PayrollCalculation(
      baseSalary: weeklySalary,
      isssDeduction: isss,
      afpDeduction: afp,
      taxDeduction: tax.toDouble(),
      bonuses: totalBonuses,
      overtimePay: totalOvertimePay,
    );
  }

  double get grossPay => baseSalary + overtimePay + bonuses;
  double get totalDeductions => isssDeduction + afpDeduction + taxDeduction + loanDeduction + absenceDeduction;
  double get netPay => grossPay - totalDeductions;
}

class PayrollEditDialog extends StatefulWidget {
  final Employee employee;
  final PayrollCalculation calculation;
  final Function(PayrollCalculation) onSave;

  const PayrollEditDialog({
    super.key,
    required this.employee,
    required this.calculation,
    required this.onSave,
  });

  @override
  State<PayrollEditDialog> createState() => _PayrollEditDialogState();
}

class _PayrollEditDialogState extends State<PayrollEditDialog> {
  late TextEditingController _overtimeController;
  late TextEditingController _bonusController;
  late TextEditingController _loanController;
  late TextEditingController _absenceController;

  @override
  void initState() {
    super.initState();
    _overtimeController = TextEditingController(text: widget.calculation.overtimePay.toString());
    _bonusController = TextEditingController(text: widget.calculation.bonuses.toString());
    _loanController = TextEditingController(text: widget.calculation.loanDeduction.toString());
    _absenceController = TextEditingController(text: widget.calculation.absenceDeduction.toString());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Editar Nómina - ${widget.employee.fullName}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _overtimeController,
              decoration: const InputDecoration(
                labelText: 'Pago Horas Extras',
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bonusController,
              decoration: const InputDecoration(
                labelText: 'Bonificaciones',
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _loanController,
              decoration: const InputDecoration(
                labelText: 'Deducción Préstamos',
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _absenceController,
              decoration: const InputDecoration(
                labelText: 'Deducción Faltas',
                prefixText: '\$',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saveChanges,
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  void _saveChanges() {
    final updatedCalculation = PayrollCalculation(
      baseSalary: widget.calculation.baseSalary,
      overtimePay: double.tryParse(_overtimeController.text) ?? 0,
      bonuses: double.tryParse(_bonusController.text) ?? 0,
      isssDeduction: widget.calculation.isssDeduction,
      afpDeduction: widget.calculation.afpDeduction,
      taxDeduction: widget.calculation.taxDeduction,
      loanDeduction: double.tryParse(_loanController.text) ?? 0,
      absenceDeduction: double.tryParse(_absenceController.text) ?? 0,
    );

    widget.onSave(updatedCalculation);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _overtimeController.dispose();
    _bonusController.dispose();
    _loanController.dispose();
    _absenceController.dispose();
    super.dispose();
  }
}
