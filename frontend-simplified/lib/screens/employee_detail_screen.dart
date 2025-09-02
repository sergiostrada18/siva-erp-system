import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../models/employee.dart';
import '../models/custody.dart';
import '../models/employee_file.dart';
import '../providers/employee_provider.dart';
import '../providers/custody_provider.dart';
import '../providers/file_provider.dart';
import '../widgets/common_widgets.dart' as common;

class EmployeeDetailScreen extends StatefulWidget {
  final String employeeId;

  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  Employee? _employee;
  List<Custody> _employeeCustodies = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadEmployeeData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployeeData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final custodyProvider = Provider.of<CustodyProvider>(context, listen: false);
      final fileProvider = Provider.of<FileProvider>(context, listen: false);

      // Cargar empleado
      _employee = await employeeProvider.getEmployee(widget.employeeId);
      
      // Cargar resguardos del empleado
      _employeeCustodies = await custodyProvider.getEmployeeCustody(
        employeeId: widget.employeeId,
        includeHistory: true,
      );

      // Cargar archivos del empleado
      await fileProvider.loadEmployeeFiles(widget.employeeId);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cargando...'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
        ),
        body: const common.LoadingWidget(message: 'Cargando información del empleado...'),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
        ),
        body: common.ErrorWidget(
          message: _error!,
          onRetry: _loadEmployeeData,
        ),
      );
    }

    if (_employee == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Empleado no encontrado'),
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
        ),
        body: const common.EmptyStateWidget(
          icon: Icons.person_off,
          title: 'Empleado no encontrado',
          subtitle: 'El empleado solicitado no existe en el sistema',
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(_employee!.fullName),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable

            onPressed: () {
              Navigator.pushNamed(
                context,
                '/employee-form',
                arguments: _employee!.employeeId,
              ).then((_) => _loadEmployeeData());
            },
            icon: const Icon(Icons.edit),
            tooltip: 'Editar empleado',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: const Color(0xFF3B82F6),
          indicatorWeight: 3,
          isScrollable: true,
          tabs: const [
            Tab(text: 'General', icon: Icon(Icons.person)),
            Tab(text: 'Expediente', icon: Icon(Icons.folder)),
            Tab(text: 'Nómina', icon: Icon(Icons.payment)),
            Tab(text: 'Habilidades', icon: Icon(Icons.stars)),
            Tab(text: 'Asistencia', icon: Icon(Icons.schedule)),
            Tab(text: 'Resguardos', icon: Icon(Icons.assignment)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralTab(),
          _buildExpedienteTab(),
          _buildNominaTab(),
          _buildHabilidadesTab(),
          _buildAsistenciaTab(),
          _buildResguardosTab(),
        ],
      ),
    );
  }

  Widget _buildGeneralTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPersonalInfoCard(),
          const SizedBox(height: 24),
          _buildContactInfoCard(),
          const SizedBox(height: 24),
          _buildJobInfoCard(),
          const SizedBox(height: 24),
          _buildStatsCard(),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Información Personal',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nombre Completo', _employee!.fullName),
            _buildInfoRow('ID Empleado', _employee!.employeeId),
            _buildInfoRow('Email', _employee!.email ?? 'No especificado'),
            _buildInfoRow('Teléfono', _employee!.phone ?? 'No especificado'),
            _buildInfoRow('Dirección', _employee!.address ?? 'No especificado'),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.contact_phone,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Información de Contacto',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Email', _employee!.email ?? 'No especificado'),
            _buildInfoRow('Teléfono', _employee!.phone ?? 'No especificado'),
            _buildInfoRow('Teléfono de Emergencia', _employee!.emergencyPhone ?? 'No especificado'),
            _buildInfoRow('Contacto de Emergencia', _employee!.emergencyContact ?? 'No especificado'),
            _buildInfoRow('Dirección', _employee!.address ?? 'No especificado'),
          ],
        ),
      ),
    );
  }

  Widget _buildJobInfoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.work,
                    color: Color(0xFFF59E0B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Información Laboral',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Puesto', _employee!.position),
            _buildInfoRow('Departamento', _employee!.department),
            _buildInfoRow('Estado', _employee!.status),
            _buildInfoRow('Fecha de Ingreso', DateFormat('dd/MM/yyyy').format(_employee!.hireDate)),
            _buildInfoRow('Salario', '\$${_employee!.salary.toStringAsFixed(2)}'),
            _buildInfoRow('Método de Pago', _employee!.paymentMethod),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    final activeCustodies = _employeeCustodies.where((c) => c.isActive).length;
    final totalCustodies = _employeeCustodies.length;
    final overdueCustodies = _employeeCustodies.where((c) => c.isOverdue).length;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.analytics,
                    color: Color(0xFF8B5CF6),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Estadísticas',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: common.InfoCard(
                    title: 'Resguardos Activos',
                    value: activeCustodies.toString(),
                    icon: Icons.assignment_turned_in,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: common.InfoCard(
                    title: 'Total Resguardos',
                    value: totalCustodies.toString(),
                    icon: Icons.assignment,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: common.InfoCard(
                    title: 'Vencidos',
                    value: overdueCustodies.toString(),
                    icon: Icons.warning,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpedienteTab() {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        return Container(
          color: const Color(0xFFF8FAFC),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con botón de subir archivo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.folder_outlined,
                              color: Color(0xFF3B82F6),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Expediente Digital',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _uploadFile(fileProvider),
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: const Text('Subir Archivo'),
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
                ),
                const SizedBox(height: 24),
                
                // Lista de archivos
                Expanded(
                  child: fileProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : fileProvider.error != null
                          ? common.ErrorWidget(
                              message: fileProvider.error!,
                              onRetry: () => fileProvider.loadEmployeeFiles(widget.employeeId),
                            )
                          : fileProvider.employeeFiles.isEmpty
                              ? const common.EmptyStateWidget(
                                  icon: Icons.folder_open,
                                  title: 'Sin archivos',
                                  subtitle: 'No hay archivos en el expediente de este empleado',
                                )
                              : _buildFilesList(fileProvider),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNominaTab() {
    return const Center(
      child: common.EmptyStateWidget(
        icon: Icons.payment,
        title: 'Nómina en Desarrollo',
        subtitle: 'Esta funcionalidad estará disponible próximamente',
      ),
    );
  }

  Widget _buildHabilidadesTab() {
    return const Center(
      child: common.EmptyStateWidget(
        icon: Icons.stars,
        title: 'Habilidades en Desarrollo',
        subtitle: 'Esta funcionalidad estará disponible próximamente',
      ),
    );
  }

  Widget _buildAsistenciaTab() {
    return const Center(
      child: common.EmptyStateWidget(
        icon: Icons.schedule,
        title: 'Asistencia en Desarrollo',
        subtitle: 'Esta funcionalidad estará disponible próximamente',
      ),
    );
  }

  Widget _buildResguardosTab() {
    if (_employeeCustodies.isEmpty) {
      return Container(
        color: const Color(0xFFF8FAFC),
        child: const common.EmptyStateWidget(
          icon: Icons.assignment,
          title: 'Sin Resguardos',
          subtitle: 'Este empleado no tiene resguardos registrados',
        ),
      );
    }

    return Container(
      color: const Color(0xFFF8FAFC),
      child: RefreshIndicator(
        onRefresh: _loadEmployeeData,
        child: ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: _employeeCustodies.length,
          itemBuilder: (context, index) {
            final custody = _employeeCustodies[index];
            return _buildCustodyCard(custody);
          },
        ),
      ),
    );
  }

  Widget _buildCustodyCard(Custody custody) {
    final isOverdue = custody.isOverdue;
    final cardColor = isOverdue ? const Color(0xFFFEF2F2) : Colors.white;
    final borderColor = isOverdue ? const Color(0xFFF87171) : const Color(0xFFE5E7EB);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'ID: ${custody.custodyId}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(custody.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tipo: ${custody.custodyTypeDisplayName}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.assignment, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${custody.assets?.length ?? custody.assetCodes.length} activo(s)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd/MM/yyyy').format(custody.assignmentDate),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (custody.expectedReturnDate != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    isOverdue ? Icons.warning : Icons.schedule,
                    size: 16,
                    color: isOverdue ? Colors.red : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Vence: ${DateFormat('dd/MM/yyyy').format(custody.expectedReturnDate!)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isOverdue ? Colors.red : null,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            const Text('Activos:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            ...((custody.assets != null && custody.assets!.isNotEmpty) 
              ? custody.assets!.map((asset) => Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('• ${asset.assetCode} - ${asset.name}'),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: asset.status == 'activo' ? Colors.green.shade100 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          asset.status,
                          style: TextStyle(
                            fontSize: 10,
                            color: asset.status == 'activo' ? Colors.green.shade800 : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
              : custody.assetCodes.map((code) => Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 2),
                  child: Text('• $code'),
                ))),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case 'activo':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'devuelto':
        color = Colors.blue;
        icon = Icons.assignment_return;
        break;
      case 'perdido':
        color = Colors.red;
        icon = Icons.error;
        break;
      case 'dañado':
        color = Colors.orange;
        icon = Icons.warning;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Chip(
      label: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: color,
      avatar: Icon(icon, color: Colors.white, size: 16),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  // Métodos para manejo de archivos
  Future<void> _uploadFile(FileProvider fileProvider) async {
    try {
      // Mostrar diálogo de subida mejorado
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildAdvancedUploadDialog(fileProvider),
      );

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Archivos subidos exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al subir archivos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildAdvancedUploadDialog(FileProvider fileProvider) {
    return SimpleUploadDialog(
      employeeId: widget.employeeId,
      fileProvider: fileProvider,
    );
  }

  Widget _buildFilesList(FileProvider fileProvider) {
    final files = fileProvider.employeeFiles;
    
    return ListView.builder(
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  file.fileIcon,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            title: Text(
              file.filename,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(file.categoryDisplayName),
                if (file.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    file.description!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      file.formattedSize,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('dd/MM/yyyy').format(file.uploadedAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) => _handleFileAction(value, file, fileProvider),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'download',
                  child: ListTile(
                    leading: Icon(Icons.download),
                    title: Text('Descargar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Editar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete, color: Colors.red),
                    title: Text('Eliminar', style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleFileAction(String action, EmployeeFile file, FileProvider fileProvider) async {
    switch (action) {
      case 'download':
        try {
          // Generar path de descarga con el nombre original del archivo
          final savePath = 'downloads/${file.filename}';
          
          final success = await fileProvider.downloadFile(
            employeeId: widget.employeeId,
            fileId: file.id,
            savePath: savePath,
          );
          
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Archivo "${file.filename}" descargado correctamente'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error al descargar el archivo "${file.filename}"'),
                backgroundColor: Colors.red,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error al descargar: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
        break;
      case 'edit':
        await _editFile(file, fileProvider);
        break;
      case 'delete':
        await _deleteFile(file, fileProvider);
        break;
    }
  }

  Future<void> _editFile(EmployeeFile file, FileProvider fileProvider) async {
    final descriptionController = TextEditingController(text: file.description ?? '');
    String selectedCategory = file.category;

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Editar: ${file.filename}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'general', child: Text('General')),
                    DropdownMenuItem(value: 'contract', child: Text('Contrato')),
                    DropdownMenuItem(value: 'identification', child: Text('Identificación')),
                    DropdownMenuItem(value: 'education', child: Text('Educación')),
                    DropdownMenuItem(value: 'medical', child: Text('Médico')),
                    DropdownMenuItem(value: 'performance', child: Text('Evaluación')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop({
                    'category': selectedCategory,
                    'description': descriptionController.text.trim(),
                  });
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );

    if (result != null) {
      final success = await fileProvider.updateFile(
        employeeId: widget.employeeId,
        fileId: file.id,
        description: result['description'],
        category: result['category'],
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Archivo actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _deleteFile(EmployeeFile file, FileProvider fileProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar "${file.filename}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await fileProvider.deleteFile(
        employeeId: widget.employeeId,
        fileId: file.id,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Archivo eliminado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}

class SimpleUploadDialog extends StatefulWidget {
  final String employeeId;
  final FileProvider fileProvider;

  const SimpleUploadDialog({
    Key? key,
    required this.employeeId,
    required this.fileProvider,
  }) : super(key: key);

  @override
  State<SimpleUploadDialog> createState() => _SimpleUploadDialogState();
}

class _SimpleUploadDialogState extends State<SimpleUploadDialog> {
  List<PlatformFile> selectedFiles = [];
  String selectedCategory = 'general';
  final TextEditingController descriptionController = TextEditingController();
  bool isUploading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.cloud_upload, color: Colors.blue),
          SizedBox(width: 8),
          Text('Subir Archivos al Expediente'),
        ],
      ),
      content: SizedBox(
        width: 500,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Configuración
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'general', child: Text('General')),
                      DropdownMenuItem(value: 'contract', child: Text('Contrato')),
                      DropdownMenuItem(value: 'identification', child: Text('Identificación')),
                      DropdownMenuItem(value: 'education', child: Text('Educación')),
                      DropdownMenuItem(value: 'medical', child: Text('Médico')),
                      DropdownMenuItem(value: 'performance', child: Text('Evaluación')),
                      DropdownMenuItem(value: 'documents', child: Text('Documentos')),
                    ],
                    onChanged: isUploading ? null : (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: isUploading ? null : _pickFiles,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Agregar Archivos'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            
            // Lista de archivos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Archivos seleccionados:', style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    if (selectedFiles.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${selectedFiles.length} archivo${selectedFiles.length != 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (selectedFiles.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: isUploading ? null : () {
                          setState(() {
                            selectedFiles.clear();
                          });
                        },
                        icon: const Icon(Icons.clear_all, size: 16),
                        label: const Text('Limpiar todo'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: selectedFiles.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay archivos seleccionados',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Haz clic en "Agregar Archivos" para seleccionar archivos',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: selectedFiles.length,
                      itemBuilder: (context, index) {
                        final file = selectedFiles[index];
                        return Card(
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Icon(
                                _getFileIcon(file.extension ?? ''),
                                color: Colors.blue.shade700,
                              ),
                            ),
                            title: Text(
                              file.name,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tamaño: ${_formatFileSize(file.size)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                if (file.extension?.isNotEmpty == true)
                                  Text(
                                    'Tipo: ${file.extension?.toUpperCase() ?? 'Desconocido'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              onPressed: isUploading ? null : () {
                                setState(() {
                                  selectedFiles.removeAt(index);
                                });
                              },
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Eliminar archivo',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isUploading ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: (selectedFiles.isEmpty || isUploading) ? null : _uploadFiles,
          icon: isUploading 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.cloud_upload),
          label: Text(
            isUploading 
                ? 'Subiendo ${selectedFiles.length} archivo${selectedFiles.length != 1 ? 's' : ''}...' 
                : 'Subir ${selectedFiles.length > 0 ? '${selectedFiles.length} ' : ''}Archivo${selectedFiles.length != 1 ? 's' : ''}'
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isUploading ? Colors.orange : null,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx', 'txt', 'xls', 'xlsx', 'ppt', 'pptx'],
        withData: true, // Necesario para web
      );

      if (result != null && result.files.isNotEmpty) {
        int newFilesCount = 0;
        int duplicatesCount = 0;
        
        for (final file in result.files) {
          // Verificar si el archivo ya está seleccionado
          final isDuplicate = selectedFiles.any((existingFile) => 
            existingFile.name == file.name && existingFile.size == file.size);
          
          if (!isDuplicate) {
            selectedFiles.add(file);
            newFilesCount++;
          } else {
            duplicatesCount++;
          }
        }

        setState(() {
          // Actualizar la UI
        });

        // Mostrar feedback
        if (newFilesCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$newFilesCount archivo${newFilesCount != 1 ? 's' : ''} agregado${newFilesCount != 1 ? 's' : ''}' +
                (duplicatesCount > 0 ? ' ($duplicatesCount duplicado${duplicatesCount != 1 ? 's' : ''} omitido${duplicatesCount != 1 ? 's' : ''})' : '')
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (duplicatesCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$duplicatesCount archivo${duplicatesCount != 1 ? 's' : ''} ya seleccionado${duplicatesCount != 1 ? 's' : ''}'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al seleccionar archivos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadFiles() async {
    setState(() {
      isUploading = true;
    });

    try {
      int successCount = 0;
      int totalFiles = selectedFiles.length;
      
      for (int i = 0; i < selectedFiles.length; i++) {
        final file = selectedFiles[i];
        
        try {
          final success = await widget.fileProvider.uploadFile(
            employeeId: widget.employeeId,
            file: file,
            description: descriptionController.text.trim().isEmpty 
                ? null 
                : descriptionController.text.trim(),
            category: selectedCategory,
          );

          if (success) {
            successCount++;
          }
        } catch (fileError) {
          print('Error subiendo archivo ${file.name}: $fileError');
          // Continuar con el siguiente archivo
        }
      }

      if (mounted) {
        Navigator.of(context).pop(successCount > 0);
        
        String message;
        Color backgroundColor;
        
        if (successCount == totalFiles) {
          message = 'Todos los archivos ($successCount) se subieron exitosamente';
          backgroundColor = Colors.green;
        } else if (successCount > 0) {
          message = '$successCount de $totalFiles archivos subidos correctamente';
          backgroundColor = Colors.orange;
        } else {
          message = 'No se pudo subir ningún archivo';
          backgroundColor = Colors.red;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error durante la subida: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      double kb = bytes / 1024;
      return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      double mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
    }
    double gb = bytes / (1024 * 1024 * 1024);
    return '${gb.toStringAsFixed(1)} GB';
  }

  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case '.pdf': 
        return Icons.picture_as_pdf;
      case '.doc':
      case '.docx': 
        return Icons.description;
      case '.xls':
      case '.xlsx':
        return Icons.table_chart;
      case '.ppt':
      case '.pptx':
        return Icons.slideshow;
      case '.jpg':
      case '.jpeg':
      case '.png':
      case '.gif':
      case '.bmp':
        return Icons.image;
      case '.txt':
        return Icons.text_fields;
      case '.zip':
      case '.rar':
      case '.7z':
        return Icons.archive;
      case '.mp4':
      case '.avi':
      case '.mov':
        return Icons.video_file;
      case '.mp3':
      case '.wav':
      case '.flac':
        return Icons.audio_file;
      default: 
        return Icons.attach_file;
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }
}
