import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee.dart';
import '../providers/employee_provider.dart';
import '../widgets/common_widgets.dart' as widgets;
import 'employee_form_screen.dart';

class EmployeeFormWrapper extends StatefulWidget {
  final String employeeId;
  final bool isEdit;

  const EmployeeFormWrapper({
    super.key,
    required this.employeeId,
    this.isEdit = false,
  });

  @override
  State<EmployeeFormWrapper> createState() => _EmployeeFormWrapperState();
}

class _EmployeeFormWrapperState extends State<EmployeeFormWrapper> {
  bool _isLoading = true;
  Employee? _employee;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEmployee();
  }

  Future<void> _loadEmployee() async {
    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final employee = await employeeProvider.getEmployee(widget.employeeId);
      if (mounted) {
        setState(() {
          _employee = employee;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: widgets.LoadingWidget(message: 'Cargando empleado...'),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: widgets.ErrorWidget(
          message: _error!,
          onRetry: _loadEmployee,
        ),
      );
    }

    return EmployeeFormScreen(
      employee: _employee,
      isEdit: widget.isEdit,
    );
  }
}
