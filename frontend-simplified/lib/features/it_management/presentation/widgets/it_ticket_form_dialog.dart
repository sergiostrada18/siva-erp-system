// 📝 IT Management Module - IT Ticket Form Dialog
// Diálogo para crear y editar tickets IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../domain/entities/it_ticket.dart';
import '../../domain/repositories/it_ticket_repository.dart';
import '../../services/analytics_service.dart';
import '../bloc/it_ticket_cubit.dart';
import '../bloc/it_ticket_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../utils/storage_util.dart';

class ITTicketFormDialog extends StatefulWidget {
  final ITTicket? ticket; // null para crear, objeto para editar

  const ITTicketFormDialog({
    super.key,
    this.ticket,
  });

  @override
  State<ITTicketFormDialog> createState() => _ITTicketFormDialogState();
}

class _ITTicketFormDialogState extends State<ITTicketFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  TicketType _selectedType = TicketType.incident;
  TicketPriority _selectedPriority = TicketPriority.medium;
  IncidentCategory _selectedCategory = IncidentCategory.other;
  ImpactSeverity _selectedSeverity = ImpactSeverity.low;
  String? _selectedAssetId;
  String? _selectedAssetName;
  
  bool _isLoading = false;
  bool _isEditMode = false;
  String? _currentUserId;
  String? _currentUserName;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.ticket != null;
    _loadCurrentUser();
    
    if (_isEditMode) {
      _loadTicketData();
    }
  }

  void _loadCurrentUser() async {
    final userData = await StorageUtil.getUserData();
    setState(() {
      _currentUserId = userData?['id']?.toString();
      _currentUserName = userData?['name']?.toString() ?? userData?['username']?.toString();
    });
  }

  void _loadTicketData() {
    final ticket = widget.ticket!;
    _titleController.text = ticket.title;
    _descriptionController.text = ticket.description;
    _selectedType = ticket.type;
    _selectedPriority = ticket.priority;
    _selectedCategory = ticket.category;
    _selectedSeverity = ticket.impact;
    _selectedAssetId = ticket.relatedAssetId;
    _selectedAssetName = ticket.relatedAssetName;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ITTicketCubit(
        repository: GetIt.I<ITTicketRepository>(),
        analyticsService: GetIt.I<ITAnalyticsService>(),
      ),
      child: BlocListener<ITTicketCubit, ITTicketState>(
        listener: _handleStateChanges,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: 500,
            constraints: const BoxConstraints(maxHeight: 700),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _buildForm(),
                  ),
                ),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Header del diálogo
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isEditMode ? Icons.edit : Icons.add,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            _isEditMode ? 'Editar Ticket' : 'Crear Nuevo Ticket',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// Formulario principal
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título del ticket
          _buildTextField(
            controller: _titleController,
            label: 'Título del Ticket',
            hint: 'Describe brevemente el problema o solicitud',
            validator: FormValidators.required,
            maxLines: 2,
          ),
          const SizedBox(height: 16),

          // Descripción
          _buildTextField(
            controller: _descriptionController,
            label: 'Descripción Detallada',
            hint: 'Proporciona todos los detalles relevantes...',
            validator: FormValidators.required,
            maxLines: 4,
          ),
          const SizedBox(height: 16),

          // Row con Tipo y Prioridad
          Row(
            children: [
              Expanded(
                child: _buildDropdown<TicketType>(
                  label: 'Tipo de Ticket',
                  value: _selectedType,
                  items: TicketType.values,
                  onChanged: (value) => setState(() => _selectedType = value!),
                  itemBuilder: (type) => _getTypeText(type),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdown<TicketPriority>(
                  label: 'Prioridad',
                  value: _selectedPriority,
                  items: TicketPriority.values,
                  onChanged: (value) => setState(() => _selectedPriority = value!),
                  itemBuilder: (priority) => _getPriorityText(priority),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Row con Categoría y Severidad
          Row(
            children: [
              Expanded(
                child: _buildDropdown<IncidentCategory>(
                  label: 'Categoría',
                  value: _selectedCategory,
                  items: IncidentCategory.values,
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                  itemBuilder: (category) => _getCategoryText(category),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdown<ImpactSeverity>(
                  label: 'Severidad del Impacto',
                  value: _selectedSeverity,
                  items: ImpactSeverity.values,
                  onChanged: (value) => setState(() => _selectedSeverity = value!),
                  itemBuilder: (severity) => _getSeverityText(severity),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Activo relacionado
          _buildAssetSelector(),
          const SizedBox(height: 20),

          // Información adicional
          _buildInfoSection(),
        ],
      ),
    );
  }

  /// Campo de texto personalizado
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: validator,
          maxLines: maxLines,
        ),
      ],
    );
  }

  /// Dropdown personalizado
  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
    required String Function(T) itemBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          value: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Text(itemBuilder(item)),
          )).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// Selector de activo relacionado
  Widget _buildAssetSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Activo Relacionado (Opcional)',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectAsset,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.devices_outlined,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedAssetName ?? 'Seleccionar activo relacionado',
                    style: TextStyle(
                      color: _selectedAssetName != null 
                          ? Colors.black87 
                          : Colors.grey[600],
                    ),
                  ),
                ),
                if (_selectedAssetName != null)
                  IconButton(
                    onPressed: () => setState(() {
                      _selectedAssetId = null;
                      _selectedAssetName = null;
                    }),
                    icon: const Icon(Icons.clear, size: 20),
                  ),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Sección de información adicional
  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Información del Ticket',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Reportado por:', _currentUserName ?? 'Usuario actual'),
          const SizedBox(height: 8),
          _buildInfoRow('Fecha:', DateTime.now().toString().split(' ')[0]),
          if (_isEditMode) ...[
            const SizedBox(height: 8),
            _buildInfoRow('Número:', widget.ticket!.ticketNumber),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.blue[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  /// Acciones del diálogo
  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(_isEditMode ? 'Actualizar' : 'Crear Ticket'),
          ),
        ],
      ),
    );
  }

  // Event Handlers

  void _handleStateChanges(BuildContext context, ITTicketState state) {
    if (state is ITTicketLoading) {
      setState(() => _isLoading = true);
    } else {
      setState(() => _isLoading = false);
      
      if (state is ITTicketCreated || state is ITTicketUpdated) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode 
                  ? 'Ticket actualizado exitosamente'
                  : 'Ticket creado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else if (state is ITTicketError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${state.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _selectAsset() async {
    // TODO: Implementar selector de activos
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Selector de activos próximamente'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No se pudo obtener información del usuario'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final ticket = ITTicket(
      id: _isEditMode ? widget.ticket!.id : '',
      ticketNumber: _isEditMode ? widget.ticket!.ticketNumber : '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      priority: _selectedPriority,
      status: _isEditMode ? widget.ticket!.status : TicketStatus.open,
      category: _selectedCategory,
      impact: _selectedSeverity,
      reportedById: _currentUserId!,
      reportedByName: _currentUserName!,
      reportedByEmail: '${_currentUserName!}@company.com', // TODO: Get real email
      relatedAssetId: _selectedAssetId,
      relatedAssetName: _selectedAssetName,
      createdAt: _isEditMode ? widget.ticket!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
      comments: _isEditMode ? widget.ticket!.comments : [],
      attachments: _isEditMode ? widget.ticket!.attachments : [],
    );

    if (_isEditMode) {
      context.read<ITTicketCubit>().updateTicket(widget.ticket!.id, ticket);
    } else {
      context.read<ITTicketCubit>().createTicket(ticket);
    }
  }

  // Helpers

  String _getTypeText(TicketType type) {
    switch (type) {
      case TicketType.incident:
        return 'Incidente';
      case TicketType.request:
        return 'Solicitud';
      case TicketType.problem:
        return 'Problema';
      case TicketType.change:
        return 'Cambio';
      case TicketType.maintenance:
        return 'Mantenimiento';
      case TicketType.consultation:
        return 'Consulta';
      case TicketType.installation:
        return 'Instalación';
      case TicketType.configuration:
        return 'Configuración';
    }
  }

  String _getPriorityText(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return 'Baja';
      case TicketPriority.medium:
        return 'Media';
      case TicketPriority.high:
        return 'Alta';
      case TicketPriority.critical:
        return 'Crítica';
      case TicketPriority.urgent:
        return 'Urgente';
    }
  }

  String _getCategoryText(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.hardware:
        return 'Hardware';
      case IncidentCategory.software:
        return 'Software';
      case IncidentCategory.network:
        return 'Red';
      case IncidentCategory.email:
        return 'Email';
      case IncidentCategory.phone:
        return 'Teléfono';
      case IncidentCategory.printer:
        return 'Impresora';
      case IncidentCategory.security:
        return 'Seguridad';
      case IncidentCategory.access:
        return 'Acceso';
      case IncidentCategory.data:
        return 'Datos';
      case IncidentCategory.backup:
        return 'Respaldo';
      case IncidentCategory.performance:
        return 'Rendimiento';
      case IncidentCategory.other:
        return 'Otro';
    }
  }

  String _getSeverityText(ImpactSeverity severity) {
    switch (severity) {
      case ImpactSeverity.minimal:
        return 'Mínimo';
      case ImpactSeverity.low:
        return 'Bajo';
      case ImpactSeverity.medium:
        return 'Medio';
      case ImpactSeverity.high:
        return 'Alto';
      case ImpactSeverity.critical:
        return 'Crítico';
    }
  }
}
