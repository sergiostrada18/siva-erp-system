import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../models/lifting_equipment.dart';
import '../models/permissions.dart';
import '../providers/lifting_provider.dart';
import '../widgets/permission_guard.dart';
import 'lifting_simulation_screen.dart';
import 'crane_selection_screen.dart';

class LiftingCalculatorScreen extends StatefulWidget {
  const LiftingCalculatorScreen({super.key});

  @override
  State<LiftingCalculatorScreen> createState() => _LiftingCalculatorScreenState();
}

class _LiftingCalculatorScreenState extends State<LiftingCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de formulario
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _loadWeightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _cgXController = TextEditingController();
  final _cgYController = TextEditingController();
  final _cgZController = TextEditingController();
  final _liftHeightController = TextEditingController();
  final _liftRadiusController = TextEditingController();
  final _slingDiameterController = TextEditingController();
  final _slingLengthController = TextEditingController();
  final _slingAngleController = TextEditingController();
  final _workingLoadLimitController = TextEditingController();

  // Variables de estado
  String _selectedSlingType = 'steel';
  int _numberOfLegs = 2;
  String _safetyLevel = 'general';
  bool _autoCalculateCenterOfGravity = true;
  
  bool _isLoading = false;
  LiftingCalculationResult? _result;
  List<String> _warnings = [];
  
  // Cálculo en tiempo real
  double _realTimeRequiredCapacity = 0.0;
  double _realTimeSafetyFactor = 0.0;

  @override
  void initState() {
    super.initState();
    
    // Valores por defecto
    _slingAngleController.text = '60';
    _workingLoadLimitController.text = '2.0';
    _slingDiameterController.text = '20';
    _slingLengthController.text = '3.0';
    
    // Listeners para cálculo en tiempo real
    _loadWeightController.addListener(_updateRealTimeCalculation);
    _liftHeightController.addListener(_updateRealTimeCalculation);
    _liftRadiusController.addListener(_updateRealTimeCalculation);
    _lengthController.addListener(_updateCenterOfGravity);
    _widthController.addListener(_updateCenterOfGravity);
    _heightController.addListener(_updateCenterOfGravity);
    _slingAngleController.addListener(_updateRealTimeCalculation);
    _workingLoadLimitController.addListener(_updateRealTimeCalculation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Izaje'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PermissionButton(
            permission: Permission.manageLiftingEquipment,
            onPressed: _showEquipmentManager,
            child: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard(),
              const SizedBox(height: 16),
              _buildRealTimeCalculationCard(),
              const SizedBox(height: 16),
              _buildBasicInfoSection(),
              const SizedBox(height: 16),
              _buildLoadSpecificationSection(),
              const SizedBox(height: 16),
              _buildSlingConfigurationSection(),
              const SizedBox(height: 16),
              _buildActionButtons(),
              if (_result != null) ...[
                const SizedBox(height: 24),
                _buildResultsSection(),
              ],
              if (_warnings.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildWarningsSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Calculadora de Izaje',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildRealTimeCalculationCard() {
    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.speed, color: Colors.green[700]),
                const SizedBox(width: 8),
                Text(
                  'Cálculo en Tiempo Real',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_realTimeRequiredCapacity > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Capacidad Requerida de Grúa:', style: TextStyle(fontWeight: FontWeight.w500)),
                  Text(
                    '${_realTimeRequiredCapacity.toStringAsFixed(1)} ton',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Factor de Seguridad Actual:', style: TextStyle(fontWeight: FontWeight.w500)),
                  Text(
                    '${_realTimeSafetyFactor.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _realTimeSafetyFactor >= 2.0 ? Colors.green[700] : Colors.red[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _realTimeSafetyFactor >= 2.0 ? Colors.green[100] : Colors.red[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      _realTimeSafetyFactor >= 2.0 ? Icons.check_circle : Icons.warning,
                      color: _realTimeSafetyFactor >= 2.0 ? Colors.green[700] : Colors.red[700],
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _realTimeSafetyFactor >= 2.0 
                          ? 'Configuración segura' 
                          : 'Factor de seguridad insuficiente',
                        style: TextStyle(
                          fontSize: 12,
                          color: _realTimeSafetyFactor >= 2.0 ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const Text(
                'Complete los campos básicos para ver el cálculo en tiempo real',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información General',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del Cálculo',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingrese un nombre';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _safetyLevel,
              decoration: const InputDecoration(
                labelText: 'Nivel de Seguridad',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General (Factor 2.0)')),
                DropdownMenuItem(value: 'critical', child: Text('Crítico (Factor 3.0)')),
                DropdownMenuItem(value: 'personnel', child: Text('Personal (Factor 4.0)')),
              ],
              onChanged: (value) {
                setState(() {
                  _safetyLevel = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadSpecificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Especificaciones de la Carga',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _loadWeightController,
                    decoration: const InputDecoration(
                      labelText: 'Peso (ton)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _liftHeightController,
                    decoration: const InputDecoration(
                      labelText: 'Altura de Izaje (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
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
                    controller: _liftRadiusController,
                    decoration: const InputDecoration(
                      labelText: 'Radio de Trabajo (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Dimensiones de la Carga',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lengthController,
                    decoration: const InputDecoration(
                      labelText: 'Largo (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _widthController,
                    decoration: const InputDecoration(
                      labelText: 'Ancho (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _heightController,
                    decoration: const InputDecoration(
                      labelText: 'Alto (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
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
                const Text(
                  'Centro de Gravedad (offset desde punto de izaje)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 16),
                Switch(
                  value: _autoCalculateCenterOfGravity,
                  onChanged: (value) {
                    setState(() {
                      _autoCalculateCenterOfGravity = value;
                      if (value) {
                        _updateCenterOfGravity();
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),
                Text(
                  _autoCalculateCenterOfGravity ? 'Automático' : 'Manual',
                  style: TextStyle(
                    fontSize: 12,
                    color: _autoCalculateCenterOfGravity ? Colors.green[700] : Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cgXController,
                    enabled: !_autoCalculateCenterOfGravity,
                    decoration: InputDecoration(
                      labelText: 'X (m)',
                      border: OutlineInputBorder(),
                      filled: _autoCalculateCenterOfGravity,
                      fillColor: _autoCalculateCenterOfGravity ? Colors.grey[100] : null,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _cgYController,
                    enabled: !_autoCalculateCenterOfGravity,
                    decoration: InputDecoration(
                      labelText: 'Y (m)',
                      border: OutlineInputBorder(),
                      filled: _autoCalculateCenterOfGravity,
                      fillColor: _autoCalculateCenterOfGravity ? Colors.grey[100] : null,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _cgZController,
                    enabled: !_autoCalculateCenterOfGravity,
                    decoration: InputDecoration(
                      labelText: 'Z (m)',
                      border: OutlineInputBorder(),
                      filled: _autoCalculateCenterOfGravity,
                      fillColor: _autoCalculateCenterOfGravity ? Colors.grey[100] : null,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlingConfigurationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración de Eslingas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSlingType,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Eslinga',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'steel', child: Text('Acero')),
                      DropdownMenuItem(value: 'synthetic', child: Text('Sintética')),
                      DropdownMenuItem(value: 'chain', child: Text('Cadena')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSlingType = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _numberOfLegs,
                    decoration: const InputDecoration(
                      labelText: 'Número de Ramales',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 2, child: Text('2 ramales')),
                      DropdownMenuItem(value: 3, child: Text('3 ramales')),
                      DropdownMenuItem(value: 4, child: Text('4 ramales')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _numberOfLegs = value!;
                      });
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
                    controller: _slingDiameterController,
                    decoration: const InputDecoration(
                      labelText: 'Diámetro (mm)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _slingLengthController,
                    decoration: const InputDecoration(
                      labelText: 'Longitud (m)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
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
                    controller: _slingAngleController,
                    decoration: const InputDecoration(
                      labelText: 'Ángulo entre Ramales (°)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      double? angle = double.tryParse(value);
                      if (angle == null || angle < 30 || angle > 90) {
                        return 'Ángulo debe estar entre 30° y 90°';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _workingLoadLimitController,
                    decoration: const InputDecoration(
                      labelText: 'Límite de Trabajo (ton)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Valor inválido';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _calculatePreview,
            icon: _isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.calculate),
            label: const Text('Calcular'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (_result != null && !_isLoading) ? _saveCalculation : null,
            icon: const Icon(Icons.save),
            label: const Text('Guardar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _result!.isSafe ? Icons.check_circle : Icons.warning,
                  color: _result!.isSafe ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Resultados del Cálculo',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _result!.isSafe ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildResultRow('Peso Total', '${_result!.totalWeight.toStringAsFixed(2)} ton'),
            _buildResultRow('Peso Accesorios', '${_result!.accessoryWeight.toStringAsFixed(2)} ton'),
            _buildResultRow('Tensión por Ramal', '${_result!.slingTensions.tensionPerLeg.toStringAsFixed(2)} ton'),
            _buildResultRow('Factor de Seguridad', '${_result!.safetyFactor.toStringAsFixed(1)}'),
            _buildResultRow('Capacidad Requerida', '${_result!.requiredCapacity.toStringAsFixed(2)} ton'),
            _buildResultRow('Momento de Vuelco', '${_result!.overturningMoment.toStringAsFixed(2)} ton·m'),
            const SizedBox(height: 16),
            if (_result!.suitableCranes.isNotEmpty) ...[
              const Text(
                'Grúas Recomendadas',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._result!.suitableCranes.take(3).map((crane) => _buildCraneRecommendation(crane)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showCraneSelection(_result!.suitableCranes),
                      icon: const Icon(Icons.build),
                      label: const Text('Ver Todas las Grúas'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showSimulation(),
                      icon: const Icon(Icons.visibility),
                      label: const Text('Simular'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                'No hay grúas disponibles que cumplan con los requerimientos',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildCraneRecommendation(CraneRecommendation crane) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.build),
        title: Text(crane.name),
        subtitle: Text(
          '${crane.typeDisplay} - ${crane.location ?? 'Sin ubicación'}\n'
          'Capacidad: ${crane.capacityAtRadius.toStringAsFixed(2)} ton '
          '(Margen: ${crane.safetyMargin.toStringAsFixed(1)}%)',
        ),
        trailing: Icon(
          crane.safetyMargin > 20 ? Icons.check_circle : Icons.warning,
          color: crane.safetyMargin > 20 ? Colors.green : Colors.orange,
        ),
      ),
    );
  }

  Widget _buildWarningsSection() {
    return Card(
      color: Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Text(
                  'Advertencias',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._warnings.map((warning) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: Colors.orange[700])),
                  Expanded(child: Text(warning)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  // Métodos de acción
  Future<void> _calculatePreview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _warnings.clear();
    });

    try {
      final calculation = _buildCalculationFromForm();
      final provider = Provider.of<LiftingProvider>(context, listen: false);
      
      // Validar configuración localmente
      final localWarnings = provider.validateConfiguration(
        calculation.slingConfiguration,
        calculation.loadWeight,
      );
      
      // Realizar cálculo en el servidor
      final result = await provider.previewCalculation(calculation);
      
      setState(() {
        _result = result;
        _warnings = [...localWarnings, ...(result?.warnings ?? [])];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en el cálculo: $e')),
      );
    }
  }

  Future<void> _saveCalculation() async {
    if (_result == null) return;

    try {
      final calculation = _buildCalculationFromForm();
      final provider = Provider.of<LiftingProvider>(context, listen: false);
      await provider.createCalculation(calculation);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cálculo guardado exitosamente')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    }
  }

  void _showCraneSelection(List<CraneRecommendation> cranes) {
    if (_result == null) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CraneSelectionScreen(
          calculationRequest: _buildCalculationFromForm(),
          calculationResult: _result!,
        ),
      ),
    );
  }

  void _showSimulation() {
    if (_result == null) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LiftingSimulationScreen(
          calculation: _buildCalculationFromForm(),
          result: _result!,
        ),
      ),
    );
  }

  void _showEquipmentManager() {
    // Implementar pantalla de gestión de equipos
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gestión de equipos - Por implementar')),
    );
  }

  LiftingCalculation _buildCalculationFromForm() {
    return LiftingCalculation(
      name: _nameController.text,
      description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      loadWeight: double.parse(_loadWeightController.text),
      loadDimensions: LoadDimensions(
        length: double.parse(_lengthController.text),
        width: double.parse(_widthController.text),
        height: double.parse(_heightController.text),
      ),
      centerOfGravity: CenterOfGravity(
        x: double.tryParse(_cgXController.text) ?? 0.0,
        y: double.tryParse(_cgYController.text) ?? 0.0,
        z: double.tryParse(_cgZController.text) ?? 0.0,
      ),
      liftHeight: double.parse(_liftHeightController.text),
      liftRadius: double.parse(_liftRadiusController.text),
      slingConfiguration: SlingConfiguration(
        slingType: _selectedSlingType,
        slingDiameter: double.parse(_slingDiameterController.text),
        slingLength: double.parse(_slingLengthController.text),
        numberOfLegs: _numberOfLegs,
        slingAngle: double.parse(_slingAngleController.text),
        workingLoadLimit: double.parse(_workingLoadLimitController.text),
      ),
      safetyLevel: _safetyLevel,
    );
  }

  void _updateRealTimeCalculation() {
    if (_loadWeightController.text.isEmpty || 
        _liftHeightController.text.isEmpty || 
        _liftRadiusController.text.isEmpty) {
      setState(() {
        _realTimeRequiredCapacity = 0.0;
        _realTimeSafetyFactor = 0.0;
      });
      return;
    }

    try {
      final weight = double.parse(_loadWeightController.text);
      final height = double.parse(_liftHeightController.text);
      final radius = double.parse(_liftRadiusController.text);
      final slingAngle = double.tryParse(_slingAngleController.text) ?? 60.0;
      final workingLoadLimit = double.tryParse(_workingLoadLimitController.text) ?? 2.0;

      // Cálculo simplificado de capacidad requerida
      final accessoryWeight = weight * 0.05; // 5% del peso como accesorios
      final totalWeight = weight + accessoryWeight;
      
      // Factor de seguridad basado en el nivel
      double safetyFactor = 2.0;
      switch (_safetyLevel) {
        case 'critical':
          safetyFactor = 3.0;
          break;
        case 'personnel':
          safetyFactor = 4.0;
          break;
        default:
          safetyFactor = 2.0;
      }
      
      // Efecto del ángulo de eslingas
      final angleEffect = 1.0 / (2.0 * math.cos(slingAngle * math.pi / 180.0));
      final slingLoad = totalWeight * angleEffect;
      
      // Capacidad requerida considerando altura y radio
      final capacityRequired = totalWeight * safetyFactor * (1.0 + height * 0.02 + radius * 0.01);
      
      // Factor de seguridad actual
      final currentSafetyFactor = workingLoadLimit / (slingLoad / _numberOfLegs);

      setState(() {
        _realTimeRequiredCapacity = capacityRequired;
        _realTimeSafetyFactor = currentSafetyFactor;
      });
    } catch (e) {
      setState(() {
        _realTimeRequiredCapacity = 0.0;
        _realTimeSafetyFactor = 0.0;
      });
    }
  }

  void _updateCenterOfGravity() {
    if (!_autoCalculateCenterOfGravity) return;

    try {
      final length = double.tryParse(_lengthController.text) ?? 0.0;
      final width = double.tryParse(_widthController.text) ?? 0.0;
      final height = double.tryParse(_heightController.text) ?? 0.0;

      // Calcular centro de gravedad automáticamente (centro geométrico)
      _cgXController.text = (length / 2).toStringAsFixed(2);
      _cgYController.text = (width / 2).toStringAsFixed(2);
      _cgZController.text = (height / 2).toStringAsFixed(2);
    } catch (e) {
      // Ignorar errores en el cálculo automático
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _loadWeightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _cgXController.dispose();
    _cgYController.dispose();
    _cgZController.dispose();
    _liftHeightController.dispose();
    _liftRadiusController.dispose();
    _slingDiameterController.dispose();
    _slingLengthController.dispose();
    _slingAngleController.dispose();
    _workingLoadLimitController.dispose();
    super.dispose();
  }
}
