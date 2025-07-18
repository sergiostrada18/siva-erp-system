import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  List<Loan> _loans = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    setState(() => _isLoading = true);
    // Simulación de carga de préstamos
    await Future.delayed(const Duration(seconds: 1));
    _loans = _generateSampleLoans();
    setState(() => _isLoading = false);
  }

  List<Loan> _generateSampleLoans() {
    return [
      Loan(
        id: '1',
        employeeId: 'EMP001',
        employeeName: 'Juan Pérez',
        amount: 5000.0,
        remainingAmount: 3500.0,
        interestRate: 12.0,
        monthlyPayment: 450.0,
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2025, 1, 15),
        status: LoanStatus.active,
        purpose: 'Compra de vehículo',
      ),
      Loan(
        id: '2',
        employeeId: 'EMP002',
        employeeName: 'María García',
        amount: 3000.0,
        remainingAmount: 1800.0,
        interestRate: 10.0,
        monthlyPayment: 280.0,
        startDate: DateTime(2024, 3, 1),
        endDate: DateTime(2025, 3, 1),
        status: LoanStatus.active,
        purpose: 'Gastos médicos',
      ),
      Loan(
        id: '3',
        employeeId: 'EMP003',
        employeeName: 'Carlos López',
        amount: 2500.0,
        remainingAmount: 0.0,
        interestRate: 8.0,
        monthlyPayment: 230.0,
        startDate: DateTime(2023, 6, 1),
        endDate: DateTime(2024, 6, 1),
        status: LoanStatus.completed,
        purpose: 'Educación',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.money, size: 32, color: Colors.green.shade700),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gestión de Préstamos',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      Text(
                        'Control de préstamos y pagos de empleados',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showNewLoanDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo Préstamo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Estadísticas
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _buildStatCard('Préstamos Activos', _getActiveLoansCount().toString(), Colors.blue)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Total Prestado', _getTotalLoanAmount(), Colors.orange)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Total Pendiente', _getTotalRemainingAmount(), Colors.red)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Pago Mensual', _getTotalMonthlyPayment(), Colors.green)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lista de préstamos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildLoansList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoansList() {
    if (_loans.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.money_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay préstamos registrados'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _loans.length,
      itemBuilder: (context, index) {
        final loan = _loans[index];
        return _buildLoanCard(loan);
      },
    );
  }

  Widget _buildLoanCard(Loan loan) {
    final progressPercent = (loan.amount - loan.remainingAmount) / loan.amount;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(loan.status).withValues(alpha: 0.2),
          child: Icon(
            _getStatusIcon(loan.status),
            color: _getStatusColor(loan.status),
          ),
        ),
        title: Text(
          loan.employeeName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Propósito: ${loan.purpose}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('Monto: \$${loan.amount.toStringAsFixed(2)}'),
                const SizedBox(width: 16),
                Text('Pendiente: \$${loan.remainingAmount.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progressPercent,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation(_getStatusColor(loan.status)),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(loan.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                loan.status.displayName,
                style: TextStyle(
                  color: _getStatusColor(loan.status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '\$${loan.monthlyPayment.toStringAsFixed(2)}/mes',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow('ID Empleado', loan.employeeId),
                _buildDetailRow('Monto Original', '\$${loan.amount.toStringAsFixed(2)}'),
                _buildDetailRow('Monto Pendiente', '\$${loan.remainingAmount.toStringAsFixed(2)}'),
                _buildDetailRow('Tasa de Interés', '${loan.interestRate}% anual'),
                _buildDetailRow('Pago Mensual', '\$${loan.monthlyPayment.toStringAsFixed(2)}'),
                _buildDetailRow('Fecha de Inicio', DateFormat('dd/MM/yyyy').format(loan.startDate)),
                _buildDetailRow('Fecha de Fin', DateFormat('dd/MM/yyyy').format(loan.endDate)),
                _buildDetailRow('Progreso', '${(progressPercent * 100).toStringAsFixed(1)}%'),
                const SizedBox(height: 16),
                if (loan.status == LoanStatus.active) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _recordPayment(loan),
                          icon: const Icon(Icons.payment),
                          label: const Text('Registrar Pago'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _editLoan(loan),
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: () => _viewLoanHistory(loan),
                    icon: const Icon(Icons.history),
                    label: const Text('Ver Historial'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Color _getStatusColor(LoanStatus status) {
    switch (status) {
      case LoanStatus.active:
        return Colors.blue;
      case LoanStatus.completed:
        return Colors.green;
      case LoanStatus.defaulted:
        return Colors.red;
      case LoanStatus.cancelled:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(LoanStatus status) {
    switch (status) {
      case LoanStatus.active:
        return Icons.access_time;
      case LoanStatus.completed:
        return Icons.check_circle;
      case LoanStatus.defaulted:
        return Icons.error;
      case LoanStatus.cancelled:
        return Icons.cancel;
    }
  }

  int _getActiveLoansCount() {
    return _loans.where((loan) => loan.status == LoanStatus.active).length;
  }

  String _getTotalLoanAmount() {
    final total = _loans.fold(0.0, (sum, loan) => sum + loan.amount);
    return '\$${total.toStringAsFixed(2)}';
  }

  String _getTotalRemainingAmount() {
    final total = _loans
        .where((loan) => loan.status == LoanStatus.active)
        .fold(0.0, (sum, loan) => sum + loan.remainingAmount);
    return '\$${total.toStringAsFixed(2)}';
  }

  String _getTotalMonthlyPayment() {
    final total = _loans
        .where((loan) => loan.status == LoanStatus.active)
        .fold(0.0, (sum, loan) => sum + loan.monthlyPayment);
    return '\$${total.toStringAsFixed(2)}';
  }

  void _showNewLoanDialog() {
    showDialog(
      context: context,
      builder: (context) => const NewLoanDialog(),
    ).then((result) {
      if (result == true) {
        _loadLoans(); // Recargar préstamos
      }
    });
  }

  void _recordPayment(Loan loan) {
    showDialog(
      context: context,
      builder: (context) => PaymentDialog(loan: loan),
    ).then((result) {
      if (result == true) {
        _loadLoans(); // Recargar préstamos
      }
    });
  }

  void _editLoan(Loan loan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editando préstamo de ${loan.employeeName}')),
    );
  }

  void _viewLoanHistory(Loan loan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Historial de ${loan.employeeName}')),
    );
  }
}

// Modelos
enum LoanStatus {
  active('Activo'),
  completed('Completado'),
  defaulted('En Mora'),
  cancelled('Cancelado');

  const LoanStatus(this.displayName);
  final String displayName;
}

class Loan {
  final String id;
  final String employeeId;
  final String employeeName;
  final double amount;
  final double remainingAmount;
  final double interestRate;
  final double monthlyPayment;
  final DateTime startDate;
  final DateTime endDate;
  final LoanStatus status;
  final String purpose;

  Loan({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.amount,
    required this.remainingAmount,
    required this.interestRate,
    required this.monthlyPayment,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.purpose,
  });
}

// Diálogos
class NewLoanDialog extends StatefulWidget {
  const NewLoanDialog({super.key});

  @override
  State<NewLoanDialog> createState() => _NewLoanDialogState();
}

class _NewLoanDialogState extends State<NewLoanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _interestController = TextEditingController(text: '12.0');
  final _termController = TextEditingController(text: '12');
  final _purposeController = TextEditingController();
  String? _selectedEmployeeId;

  @override
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Préstamo'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedEmployeeId,
                decoration: const InputDecoration(labelText: 'Empleado'),
                items: const [
                  DropdownMenuItem(value: 'EMP001', child: Text('Juan Pérez')),
                  DropdownMenuItem(value: 'EMP002', child: Text('María García')),
                  DropdownMenuItem(value: 'EMP003', child: Text('Carlos López')),
                ],
                onChanged: (value) => setState(() => _selectedEmployeeId = value),
                validator: (value) => value == null ? 'Seleccione un empleado' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Monto del Préstamo',
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty == true ? 'Ingrese el monto' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _interestController,
                decoration: const InputDecoration(
                  labelText: 'Tasa de Interés Anual',
                  suffixText: '%',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _termController,
                decoration: const InputDecoration(
                  labelText: 'Plazo',
                  suffixText: 'meses',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purposeController,
                decoration: const InputDecoration(labelText: 'Propósito del Préstamo'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _createLoan,
          child: const Text('Crear Préstamo'),
        ),
      ],
    );
  }

  void _createLoan() {
    if (_formKey.currentState?.validate() == true) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Préstamo creado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

class PaymentDialog extends StatefulWidget {
  final Loan loan;

  const PaymentDialog({super.key, required this.loan});

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.loan.monthlyPayment.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Registrar Pago - ${widget.loan.employeeName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Pendiente: \$${widget.loan.remainingAmount.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            decoration: const InputDecoration(
              labelText: 'Monto del Pago',
              prefixText: '\$',
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _recordPayment,
          child: const Text('Registrar'),
        ),
      ],
    );
  }

  void _recordPayment() {
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pago registrado exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
