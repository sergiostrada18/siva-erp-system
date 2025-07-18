/// Widget de filtros para el módulo de resguardos
/// Implementa filtros por estado y empleado con Material Design 3
library;

import 'package:flutter/material.dart';
import '../../domain/entities/custody.dart';

class CustodyFilters extends StatefulWidget {
  final Function(CustodyStatus?)? onStatusFilter;
  final Function(String?)? onEmployeeFilter;

  const CustodyFilters({
    super.key,
    this.onStatusFilter,
    this.onEmployeeFilter,
  });

  @override
  State<CustodyFilters> createState() => _CustodyFiltersState();
}

class _CustodyFiltersState extends State<CustodyFilters> {
  CustodyStatus? _selectedStatus;
  String? _selectedEmployee;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatusFilter(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEmployeeFilter(),
        ),
        const SizedBox(width: 12),
        _buildClearFiltersButton(),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return DropdownButtonFormField<CustodyStatus?>(
      value: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'Estado',
        prefixIcon: const Icon(Icons.filter_list, color: Color(0xFF64748B)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB)),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: [
        const DropdownMenuItem<CustodyStatus?>(
          value: null,
          child: Text('Todos los estados'),
        ),
        ...CustodyStatus.values.map((status) => DropdownMenuItem(
          value: status,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(_getStatusText(status)),
            ],
          ),
        )),
      ],
      onChanged: (status) {
        setState(() {
          _selectedStatus = status;
        });
        widget.onStatusFilter?.call(status);
      },
    );
  }

  Widget _buildEmployeeFilter() {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Empleado',
        hintText: 'Buscar por nombre...',
        prefixIcon: const Icon(Icons.person_search, color: Color(0xFF64748B)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB)),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onChanged: (value) {
        setState(() {
          _selectedEmployee = value.isNotEmpty ? value : null;
        });
        widget.onEmployeeFilter?.call(_selectedEmployee);
      },
    );
  }

  Widget _buildClearFiltersButton() {
    final hasFilters = _selectedStatus != null || _selectedEmployee != null;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: IconButton(
        onPressed: hasFilters ? _clearFilters : null,
        icon: Icon(
          Icons.clear_all,
          color: hasFilters ? const Color(0xFF64748B) : Colors.grey[400],
        ),
        tooltip: 'Limpiar filtros',
        style: IconButton.styleFrom(
          backgroundColor: hasFilters 
              ? const Color(0xFF64748B).withValues(alpha: 0.1)
              : Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedEmployee = null;
    });
    widget.onStatusFilter?.call(null);
    widget.onEmployeeFilter?.call(null);
  }

  Color _getStatusColor(CustodyStatus status) {
    switch (status) {
      case CustodyStatus.active:
        return const Color(0xFF059669);
      case CustodyStatus.returned:
        return const Color(0xFF64748B);
      case CustodyStatus.lost:
        return const Color(0xFFDC2626);
      case CustodyStatus.damaged:
        return const Color(0xFFF59E0B);
    }
  }

  String _getStatusText(CustodyStatus status) {
    switch (status) {
      case CustodyStatus.active:
        return 'Activo';
      case CustodyStatus.returned:
        return 'Devuelto';
      case CustodyStatus.lost:
        return 'Perdido';
      case CustodyStatus.damaged:
        return 'Dañado';
    }
  }
}
