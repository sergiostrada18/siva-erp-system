import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Pantalla de gestión de seguros
/// Implementa Clean Architecture y principios SOLID
class InsuranceManagementScreen extends StatefulWidget {
  const InsuranceManagementScreen({Key? key}) : super(key: key);

  @override
  State<InsuranceManagementScreen> createState() => _InsuranceManagementScreenState();
}

class _InsuranceManagementScreenState extends State<InsuranceManagementScreen> {
  List<Map<String, dynamic>> insurancePolicies = [];
  Map<String, dynamic> insuranceStats = {};
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadInsuranceData();
  }

  Future<void> _loadInsuranceData() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      // Cargar pólizas de seguro
      final response = await http.get(
        Uri.parse('http://localhost:8000/api/v1/logistics/insurance/'),
        headers: {'accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          insurancePolicies = List<Map<String, dynamic>>.from(data);
          isLoading = false;
        });
        
        // Calcular estadísticas
        _calculateStats();
      } else {
        setState(() {
          error = 'Error al cargar pólizas: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error de conexión: $e';
        isLoading = false;
      });
    }
  }

  void _calculateStats() {
    int active = 0;
    int expiring = 0;
    int expired = 0;
    int renewals = 0;

    final now = DateTime.now();
    
    for (final policy in insurancePolicies) {
      final status = policy['status'] ?? '';
      
      if (status == 'activa') {
        active++;
        
        // Verificar si vence pronto (próximos 30 días)
        final endDateStr = policy['end_date'];
        if (endDateStr != null) {
          try {
            final endDate = DateTime.parse(endDateStr);
            final daysToExpiry = endDate.difference(now).inDays;
            
            if (daysToExpiry <= 30 && daysToExpiry > 0) {
              expiring++;
            }
          } catch (e) {
            // Ignorar errores de parsing de fecha
          }
        }
      } else if (status == 'vencida') {
        expired++;
      }
      
      // Contar renovaciones (aquí puedes implementar lógica específica)
      renewals = expiring; // Por simplicidad, usar las que están por vencer
    }

    setState(() {
      insuranceStats = {
        'active': active,
        'expiring': expiring,
        'expired': expired,
        'renewals': renewals,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Seguros'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInsuranceData,
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showNotifications(context),
            tooltip: 'Notificaciones de vencimiento',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNewInsurance(context),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Agregar póliza de seguro',
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando pólizas de seguro...'),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error al cargar datos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadInsuranceData,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Estadísticas rápidas
        _buildStatsSection(),
        // Lista de seguros
        Expanded(
          child: _buildInsuranceList(),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'Pólizas Activas',
              value: '${insuranceStats['active'] ?? 0}',
              icon: Icons.security,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Por Vencer',
              value: '${insuranceStats['expiring'] ?? 0}',
              icon: Icons.warning,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Vencidas',
              value: '${insuranceStats['expired'] ?? 0}',
              icon: Icons.error,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              title: 'Renovaciones',
              value: '${insuranceStats['renewals'] ?? 0}',
              icon: Icons.refresh,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsuranceList() {
    if (insurancePolicies.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildEmptyState(),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.security, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  'Pólizas de Seguro (${insurancePolicies.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: insurancePolicies.length,
              itemBuilder: (context, index) {
                final policy = insurancePolicies[index];
                return _InsurancePolicyCard(policy: policy);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.security_outlined,
            size: 80,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No hay pólizas de seguro registradas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Las pólizas de seguro aparecerán aquí',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          Text(
            'Gestiona seguros de vehículos, equipos y más',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notificaciones de vencimiento - En desarrollo'),
        backgroundColor: Colors.teal,
      ),
    );
  }

  void _addNewInsurance(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AddInsurancePolicyDialog(
        onPolicyCreated: () {
          _loadInsuranceData();
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _InsurancePolicyCard extends StatelessWidget {
  final Map<String, dynamic> policy;

  const _InsurancePolicyCard({required this.policy});

  @override
  Widget build(BuildContext context) {
    final policyNumber = policy['policy_number'] ?? 'N/A';
    final policyName = policy['policy_name'] ?? 'Sin nombre';
    final company = policy['insurance_company'] ?? 'Sin compañía';
    final status = policy['status'] ?? 'desconocido';
    final premiumAmount = policy['premium_amount']?.toString() ?? '0';
    final coverageAmount = policy['coverage_amount']?.toString() ?? '0';
    final assetName = policy['asset_name'] ?? 'Sin activo';

    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.help;

    switch (status) {
      case 'activa':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'vencida':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case 'por_vencer':
        statusColor = Colors.orange;
        statusIcon = Icons.warning;
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.2),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          policyNumber,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Activo: $assetName'),
            Text('Compañía: $company'),
            Text('Prima: \$${double.tryParse(premiumAmount)?.toStringAsFixed(2) ?? premiumAmount}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '\$${double.tryParse(coverageAmount)?.toStringAsFixed(0) ?? coverageAmount}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        onTap: () {
          _showPolicyDetails(context, policy);
        },
      ),
    );
  }

  void _showPolicyDetails(BuildContext context, Map<String, dynamic> policy) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Póliza ${policy['policy_number'] ?? 'N/A'}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow('Nombre:', policy['policy_name'] ?? 'N/A'),
              _DetailRow('Compañía:', policy['insurance_company'] ?? 'N/A'),
              _DetailRow('Tipo:', policy['insurance_type'] ?? 'N/A'),
              _DetailRow('Estado:', policy['status'] ?? 'N/A'),
              _DetailRow('Activo:', policy['asset_name'] ?? 'N/A'),
              _DetailRow('Prima Anual:', '\$${policy['premium_amount']?.toString() ?? '0'}'),
              _DetailRow('Cobertura:', '\$${policy['coverage_amount']?.toString() ?? '0'}'),
              _DetailRow('Deducible:', '\$${policy['deductible']?.toString() ?? '0'}'),
              if (policy['start_date'] != null)
                _DetailRow('Inicio:', _formatDate(policy['start_date'])),
              if (policy['end_date'] != null)
                _DetailRow('Vencimiento:', _formatDate(policy['end_date'])),
              if (policy['agent_name'] != null)
                _DetailRow('Agente:', policy['agent_name']),
              if (policy['notes'] != null)
                _DetailRow('Notas:', policy['notes']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _AddInsurancePolicyDialog extends StatefulWidget {
  final VoidCallback onPolicyCreated;

  const _AddInsurancePolicyDialog({required this.onPolicyCreated});

  @override
  State<_AddInsurancePolicyDialog> createState() => _AddInsurancePolicyDialogState();
}

class _AddInsurancePolicyDialogState extends State<_AddInsurancePolicyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _policyNumberController = TextEditingController();
  final _policyNameController = TextEditingController();
  final _companyController = TextEditingController();
  final _assetNameController = TextEditingController();
  final _premiumController = TextEditingController();
  final _coverageController = TextEditingController();
  final _deductibleController = TextEditingController();
  final _agentNameController = TextEditingController();
  final _agentPhoneController = TextEditingController();
  final _agentEmailController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedInsuranceType = 'vehiculo';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 365));
  bool _isSubmitting = false;

  final List<String> _insuranceTypes = [
    'vehiculo',
    'equipo',
    'embarcacion',
    'responsabilidad_civil',
    'todo_riesgo',
  ];

  final Map<String, String> _insuranceTypeLabels = {
    'vehiculo': 'Vehículo',
    'equipo': 'Equipo',
    'embarcacion': 'Embarcación',
    'responsabilidad_civil': 'Responsabilidad Civil',
    'todo_riesgo': 'Todo Riesgo',
  };

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.security, color: Colors.teal, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Agregar Póliza de Seguro',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _policyNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Número de Póliza *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _policyNameController,
                              decoration: const InputDecoration(
                                labelText: 'Nombre de Póliza *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _companyController,
                              decoration: const InputDecoration(
                                labelText: 'Compañía Aseguradora *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedInsuranceType,
                              decoration: const InputDecoration(
                                labelText: 'Tipo de Seguro *',
                                border: OutlineInputBorder(),
                              ),
                              items: _insuranceTypes.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(_insuranceTypeLabels[type] ?? type),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedInsuranceType = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _assetNameController,
                        decoration: const InputDecoration(
                          labelText: 'Activo Asegurado',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _premiumController,
                              decoration: const InputDecoration(
                                labelText: 'Prima Anual (\$) *',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Ingrese un número válido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _coverageController,
                              decoration: const InputDecoration(
                                labelText: 'Cobertura (\$) *',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Ingrese un número válido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _deductibleController,
                              decoration: const InputDecoration(
                                labelText: 'Deducible (\$)',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectDate(context, true),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Fecha de Inicio *',
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(
                                  '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => _selectDate(context, false),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Fecha de Vencimiento *',
                                  border: OutlineInputBorder(),
                                ),
                                child: Text(
                                  '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _agentNameController,
                              decoration: const InputDecoration(
                                labelText: 'Nombre del Agente',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _agentPhoneController,
                              decoration: const InputDecoration(
                                labelText: 'Teléfono del Agente',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _agentEmailController,
                        decoration: const InputDecoration(
                          labelText: 'Email del Agente',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notas Adicionales',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar Póliza'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final policyData = {
        'policy_number': _policyNumberController.text,
        'policy_name': _policyNameController.text,
        'insurance_company': _companyController.text,
        'insurance_type': _selectedInsuranceType,
        'asset_name': _assetNameController.text.isNotEmpty ? _assetNameController.text : null,
        'start_date': _startDate.toIso8601String(),
        'end_date': _endDate.toIso8601String(),
        'premium_amount': _premiumController.text,
        'coverage_amount': _coverageController.text,
        'deductible': _deductibleController.text.isNotEmpty ? _deductibleController.text : '0',
        'agent_name': _agentNameController.text.isNotEmpty ? _agentNameController.text : null,
        'agent_phone': _agentPhoneController.text.isNotEmpty ? _agentPhoneController.text : null,
        'agent_email': _agentEmailController.text.isNotEmpty ? _agentEmailController.text : null,
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
      };

      final response = await http.post(
        Uri.parse('http://localhost:8000/api/v1/logistics/insurance/'),
        headers: {
          'Content-Type': 'application/json',
          'accept': 'application/json',
        },
        body: json.encode(policyData),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Póliza de seguro creada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          widget.onPolicyCreated();
        }
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Error al crear la póliza');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _policyNumberController.dispose();
    _policyNameController.dispose();
    _companyController.dispose();
    _assetNameController.dispose();
    _premiumController.dispose();
    _coverageController.dispose();
    _deductibleController.dispose();
    _agentNameController.dispose();
    _agentPhoneController.dispose();
    _agentEmailController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
