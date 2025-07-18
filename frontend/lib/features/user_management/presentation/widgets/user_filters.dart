// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - User Filters Widget

import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';

class UserFilters extends StatefulWidget {
  final UserRole? selectedRole;
  final UserStatus? selectedStatus;
  final String? selectedDepartment;
  final List<String> availableDepartments;
  final Function(UserRole?) onRoleChanged;
  final Function(UserStatus?) onStatusChanged;
  final Function(String?) onDepartmentChanged;
  final VoidCallback onClearFilters;

  const UserFilters({
    super.key,
    this.selectedRole,
    this.selectedStatus,
    this.selectedDepartment,
    required this.availableDepartments,
    required this.onRoleChanged,
    required this.onStatusChanged,
    required this.onDepartmentChanged,
    required this.onClearFilters,
  });

  @override
  State<UserFilters> createState() => _UserFiltersState();
}

class _UserFiltersState extends State<UserFilters> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.grey[50]!, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.filter_list,
                      color: Colors.blue[700],
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Filtros',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (_hasActiveFilters())
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getActiveFiltersCount().toString(),
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.grey[600],
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildRoleFilter(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatusFilter(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDepartmentFilter(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildClearButton(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRoleFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rol',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<UserRole>(
          value: widget.selectedRole,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue[500]!),
            ),
          ),
          hint: const Text('Todos los roles'),
          items: UserRole.values.map((role) {
            return DropdownMenuItem<UserRole>(
              value: role,
              child: Text(_getRoleDisplayName(role)),
            );
          }).toList(),
          onChanged: widget.onRoleChanged,
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estado',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<UserStatus>(
          value: widget.selectedStatus,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue[500]!),
            ),
          ),
          hint: const Text('Todos los estados'),
          items: UserStatus.values.map((status) {
            return DropdownMenuItem<UserStatus>(
              value: status,
              child: Text(_getStatusDisplayName(status)),
            );
          }).toList(),
          onChanged: widget.onStatusChanged,
        ),
      ],
    );
  }

  Widget _buildDepartmentFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Departamento',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: widget.selectedDepartment,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue[500]!),
            ),
          ),
          hint: const Text('Todos los departamentos'),
          items: widget.availableDepartments.map((department) {
            return DropdownMenuItem<String>(
              value: department,
              child: Text(department),
            );
          }).toList(),
          onChanged: widget.onDepartmentChanged,
        ),
      ],
    );
  }

  Widget _buildClearButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22), // Para alinear con otros campos
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _hasActiveFilters() ? widget.onClearFilters : null,
            icon: const Icon(Icons.clear, size: 18),
            label: const Text('Limpiar'),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              backgroundColor: Colors.grey[100],
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _hasActiveFilters() {
    return widget.selectedRole != null ||
           widget.selectedStatus != null ||
           widget.selectedDepartment != null;
  }

  int _getActiveFiltersCount() {
    int count = 0;
    if (widget.selectedRole != null) count++;
    if (widget.selectedStatus != null) count++;
    if (widget.selectedDepartment != null) count++;
    return count;
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.manager:
        return 'Gerente';
      case UserRole.employee:
        return 'Empleado';
      case UserRole.viewer:
        return 'Visor';
      case UserRole.itManager:
        return 'Gerente IT';
      case UserRole.itTechnician:
        return 'Técnico IT';
    }
  }

  String _getStatusDisplayName(UserStatus status) {
    switch (status) {
      case UserStatus.active:
        return 'Activo';
      case UserStatus.inactive:
        return 'Inactivo';
      case UserStatus.suspended:
        return 'Suspendido';
      case UserStatus.pending:
        return 'Pendiente';
    }
  }
}
