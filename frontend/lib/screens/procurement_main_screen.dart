import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/procurement_provider.dart';
import '../models/procurement.dart';
import '../utils/app_colors.dart';
import '../widgets/permission_guard.dart';
import '../models/permissions.dart';

class ProcurementMainScreen extends StatefulWidget {
  const ProcurementMainScreen({super.key});

  @override
  State<ProcurementMainScreen> createState() => _ProcurementMainScreenState();
}

class _ProcurementMainScreenState extends State<ProcurementMainScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final provider = Provider.of<ProcurementProvider>(context, listen: false);
    provider.fetchSuppliers();
    provider.fetchPurchaseOrders();
    provider.fetchPurchaseRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          _buildStatsCards(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSuppliersTab(),
                _buildQuotationsTab(),
                _buildRequisitionsTab(),
                _buildPurchaseOrdersTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.shopping_cart,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Módulo de Compras',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              Text(
                'Gestión integral de procurement',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        PermissionButton(
          permission: Permission.createSuppliers,
          onPressed: () => _showCreateSupplierDialog(),
          child: OutlinedButton.icon(
            onPressed: () => _showCreateSupplierDialog(),
            icon: const Icon(Icons.add_business),
            label: const Text('Nuevo Proveedor'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        PermissionButton(
          permission: Permission.createPurchaseRequests,
          onPressed: () => _showCreateRequisitionDialog(),
          child: ElevatedButton.icon(
            onPressed: () => _showCreateRequisitionDialog(),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Nueva Requisición'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Consumer<ProcurementProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Proveedores',
                  value: '${provider.suppliers.length}',
                  icon: Icons.business,
                  color: const Color(0xFF10B981),
                  subtitle: 'Activos',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Requisiciones',
                  value: '${provider.purchaseRequests.length}',
                  icon: Icons.assignment,
                  color: const Color(0xFF3B82F6),
                  subtitle: 'Pendientes',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Órdenes de Compra',
                  value: '${provider.purchaseOrders.length}',
                  icon: Icons.shopping_bag,
                  color: const Color(0xFFF59E0B),
                  subtitle: 'Este mes',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Ahorro Total',
                  value: '\$245K',
                  icon: Icons.savings,
                  color: const Color(0xFF8B5CF6),
                  subtitle: 'Este año',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: const Color(0xFF64748B),
        indicatorColor: AppColors.primary,
        tabs: const [
          Tab(
            icon: Icon(Icons.business),
            text: 'Proveedores',
          ),
          Tab(
            icon: Icon(Icons.request_quote),
            text: 'Cotizaciones',
          ),
          Tab(
            icon: Icon(Icons.assignment),
            text: 'Requisiciones',
          ),
          Tab(
            icon: Icon(Icons.shopping_bag),
            text: 'Órdenes',
          ),
        ],
      ),
    );
  }

  Widget _buildSuppliersTab() {
    return Consumer<ProcurementProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.suppliers.isEmpty) {
          return _buildEmptyState(
            icon: Icons.business,
            title: 'No hay proveedores',
            subtitle: 'Comienza agregando tu primer proveedor',
            action: () => _showCreateSupplierDialog(),
            actionLabel: 'Agregar Proveedor',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: provider.suppliers.length,
          itemBuilder: (context, index) {
            final supplier = provider.suppliers[index];
            return _buildSupplierCard(supplier);
          },
        );
      },
    );
  }

  Widget _buildSupplierCard(Supplier supplier) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.business,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplier.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      supplier.category,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(supplier.isActive ? 'active' : 'inactive'),
              const SizedBox(width: 12),
              PopupMenuButton<String>(
                onSelected: (value) => _handleSupplierAction(value, supplier),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility, size: 16),
                        SizedBox(width: 8),
                        Text('Ver detalles'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'toggle_status',
                    child: Row(
                      children: [
                        Icon(Icons.toggle_on, size: 16),
                        SizedBox(width: 8),
                        Text('Cambiar estado'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip(Icons.email, supplier.email),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.phone, supplier.phone),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.star, '${supplier.rating}/5'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    
    switch (status.toLowerCase()) {
      case 'active':
        color = const Color(0xFF10B981);
        label = 'Activo';
        break;
      case 'inactive':
        color = const Color(0xFFF59E0B);
        label = 'Inactivo';
        break;
      default:
        color = const Color(0xFF6B7280);
        label = 'Desconocido';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF64748B)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotationsTab() {
    return _buildEmptyState(
      icon: Icons.request_quote,
      title: 'Cotizaciones',
      subtitle: 'Gestiona cotizaciones de proveedores',
      action: () => _showQuotationsList(),
      actionLabel: 'Ver Cotizaciones',
    );
  }

  Widget _buildRequisitionsTab() {
    return Consumer<ProcurementProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.purchaseRequests.isEmpty) {
          return _buildEmptyState(
            icon: Icons.assignment,
            title: 'No hay requisiciones',
            subtitle: 'Crea una nueva requisición de compra',
            action: () => _showCreateRequisitionDialog(),
            actionLabel: 'Nueva Requisición',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: provider.purchaseRequests.length,
          itemBuilder: (context, index) {
            final request = provider.purchaseRequests[index];
            return _buildRequisitionCard(request);
          },
        );
      },
    );
  }

  Widget _buildRequisitionCard(PurchaseRequest request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.assignment,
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
                      request.description,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Por: ${request.requestedBy}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(request.status.name),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            request.description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF374151),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip(Icons.calendar_today, 
                request.date.toString().split(' ')[0]),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.attach_money, '\$${request.estimatedCost}'),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.priority_high, request.priority.name),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseOrdersTab() {
    return _buildEmptyState(
      icon: Icons.shopping_bag,
      title: 'Órdenes de Compra',
      subtitle: 'Gestiona órdenes de compra y seguimiento',
      action: () => _showPurchaseOrdersList(),
      actionLabel: 'Ver Órdenes',
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback action,
    required String actionLabel,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: action,
            icon: const Icon(Icons.add),
            label: Text(actionLabel),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateSupplierDialog() {
    showDialog(
      context: context,
      builder: (context) => _CreateSupplierDialog(),
    );
  }

  void _showCreateRequisitionDialog() {
    showDialog(
      context: context,
      builder: (context) => _CreateRequisitionDialog(),
    );
  }

  void _showQuotationsList() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Funcionalidad de cotizaciones disponible')),
    );
  }

  void _showPurchaseOrdersList() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Funcionalidad de órdenes disponible')),
    );
  }

  void _handleSupplierAction(String action, Supplier supplier) {
    switch (action) {
      case 'edit':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Edición de proveedor disponible')),
        );
        break;
      case 'view':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vista de detalles disponible')),
        );
        break;
      case 'toggle_status':
        _toggleSupplierStatus(supplier);
        break;
    }
  }

  void _toggleSupplierStatus(Supplier supplier) async {
    final provider = Provider.of<ProcurementProvider>(context, listen: false);
    if (supplier.id == null) return;
    
    final success = await provider.toggleSupplierStatus(supplier.id!);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estado del proveedor actualizado')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${provider.errorMessage}')),
      );
    }
  }
}

// Diálogo para crear proveedor
class _CreateSupplierDialog extends StatefulWidget {
  @override
  State<_CreateSupplierDialog> createState() => _CreateSupplierDialogState();
}

class _CreateSupplierDialogState extends State<_CreateSupplierDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedCategory = 'Materiales de Construcción';
  bool _isLoading = false;

  final List<String> _categories = [
    'Materiales de Construcción',
    'Equipos de Oficina',
    'Servicios Profesionales',
    'Tecnología',
    'Mantenimiento',
    'Suministros',
    'Otros'
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Proveedor'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la empresa',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el nombre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contactPersonController,
                  decoration: const InputDecoration(
                    labelText: 'Persona de contacto',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa la persona de contacto';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el email';
                    }
                    if (!value.contains('@')) {
                      return 'Por favor ingresa un email válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el teléfono';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Dirección',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createSupplier,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _createSupplier() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final provider = Provider.of<ProcurementProvider>(context, listen: false);
    
    final supplier = Supplier(
      name: _nameController.text,
      contactPerson: _contactPersonController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      category: _selectedCategory,
      address: _addressController.text.isEmpty ? null : _addressController.text,
      rating: 0.0,
      isActive: true,
    );

    final success = await provider.createSupplier(supplier);

    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Proveedor creado exitosamente')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${provider.errorMessage}')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactPersonController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}

// Diálogo para crear requisición
class _CreateRequisitionDialog extends StatefulWidget {
  @override
  State<_CreateRequisitionDialog> createState() => _CreateRequisitionDialogState();
}

class _CreateRequisitionDialogState extends State<_CreateRequisitionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _justificationController = TextEditingController();
  final _estimatedCostController = TextEditingController();
  PurchaseRequestPriority _selectedPriority = PurchaseRequestPriority.medium;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva Requisición'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa la descripción';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _departmentController,
                  decoration: const InputDecoration(
                    labelText: 'Departamento',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el departamento';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _estimatedCostController,
                  decoration: const InputDecoration(
                    labelText: 'Costo estimado',
                    border: OutlineInputBorder(),
                    prefixText: '\$',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el costo estimado';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Por favor ingresa un número válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<PurchaseRequestPriority>(
                  value: _selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Prioridad',
                    border: OutlineInputBorder(),
                  ),
                  items: PurchaseRequestPriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(_priorityDisplayName(priority)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPriority = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _justificationController,
                  decoration: const InputDecoration(
                    labelText: 'Justificación',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa la justificación';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createRequisition,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Crear'),
        ),
      ],
    );
  }

  String _priorityDisplayName(PurchaseRequestPriority priority) {
    switch (priority) {
      case PurchaseRequestPriority.low:
        return 'Baja';
      case PurchaseRequestPriority.medium:
        return 'Media';
      case PurchaseRequestPriority.high:
        return 'Alta';
      case PurchaseRequestPriority.urgent:
        return 'Urgente';
    }
  }

  Future<void> _createRequisition() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final provider = Provider.of<ProcurementProvider>(context, listen: false);
    
    final request = PurchaseRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestedBy: 'admin@example.com',
      department: _departmentController.text,
      date: DateTime.now(),
      description: _descriptionController.text,
      priority: _selectedPriority,
      status: PurchaseRequestStatus.pending,
      estimatedCost: double.parse(_estimatedCostController.text),
      justification: _justificationController.text,
    );

    final success = await provider.createPurchaseRequest(request);

    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Requisición creada exitosamente')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${provider.errorMessage}')),
      );
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _departmentController.dispose();
    _justificationController.dispose();
    _estimatedCostController.dispose();
    super.dispose();
  }
}
