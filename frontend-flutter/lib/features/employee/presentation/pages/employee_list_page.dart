import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/components/custom_button.dart';
import '../../../../shared/themes/app_theme.dart';

/// Employee list page
class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empleados'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Navigate to add employee
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Agregar empleado próximamente')),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(UIConstants.spacingM),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar empleados...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                // TODO: Implement search
              },
            ),
          ),
          
          // Filter chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: UIConstants.spacingM),
              children: [
                _buildFilterChip('Todos', true),
                const SizedBox(width: UIConstants.spacingS),
                _buildFilterChip('Activos', false),
                const SizedBox(width: UIConstants.spacingS),
                _buildFilterChip('Inactivos', false),
                const SizedBox(width: UIConstants.spacingS),
                _buildFilterChip('IT', false),
                const SizedBox(width: UIConstants.spacingS),
                _buildFilterChip('RRHH', false),
              ],
            ),
          ),
          
          // Employee list
          Expanded(
            child: _buildEmployeeList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to add employee
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Agregar empleado próximamente')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        // TODO: Implement filter
      },
    );
  }

  Widget _buildEmployeeList() {
    // Mock data for demonstration
    final employees = List.generate(
      10,
      (index) => {
        'id': 'emp_$index',
        'name': 'Empleado ${index + 1}',
        'position': index % 2 == 0 ? 'Desarrollador' : 'Analista',
        'department': index % 3 == 0 ? 'IT' : 'RRHH',
        'status': index % 4 == 0 ? 'Inactivo' : 'Activo',
        'email': 'empleado${index + 1}@empresa.com',
      },
    );

    return ListView.builder(
      padding: const EdgeInsets.all(UIConstants.spacingM),
      itemCount: employees.length,
      itemBuilder: (context, index) {
        final employee = employees[index];
        return _buildEmployeeCard(employee);
      },
    );
  }

  Widget _buildEmployeeCard(Map<String, String> employee) {
    final isActive = employee['status'] == 'Activo';
    
    return Card(
      margin: const EdgeInsets.only(bottom: UIConstants.spacingM),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? AppTheme.successColor : Colors.grey,
          child: Text(
            employee['name']![0],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          employee['name']!,
          style: AppTextStyles.labelLarge,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${employee['position']} - ${employee['department']}'),
            Text(
              employee['email']!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: UIConstants.spacingS,
                vertical: UIConstants.spacingXS,
              ),
              decoration: BoxDecoration(
                color: isActive 
                    ? AppTheme.successColor.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(UIConstants.radiusS),
                border: Border.all(
                  color: isActive ? AppTheme.successColor : Colors.grey,
                ),
              ),
              child: Text(
                employee['status']!,
                style: AppTextStyles.labelSmall.copyWith(
                  color: isActive ? AppTheme.successColor : Colors.grey,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                _showEmployeeOptions(context, employee);
              },
              icon: const Icon(Icons.more_vert),
            ),
          ],
        ),
        onTap: () {
          // TODO: Navigate to employee detail
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ver detalles de ${employee['name']}'),
            ),
          );
        },
      ),
    );
  }

  void _showEmployeeOptions(BuildContext context, Map<String, String> employee) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Ver Detalles'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Ver detalles de ${employee['name']}'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Editar ${employee['name']}'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: const Text('Asignar Activos'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Asignar activos a ${employee['name']}'),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.delete_outlined,
                color: AppTheme.errorColor,
              ),
              title: Text(
                'Eliminar',
                style: TextStyle(color: AppTheme.errorColor),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, employee);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Map<String, String> employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text(
          '¿Está seguro que desea eliminar a ${employee['name']}?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          CustomButton(
            text: 'Eliminar',
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${employee['name']} eliminado'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            variant: ButtonVariant.text,
          ),
        ],
      ),
    );
  }
}