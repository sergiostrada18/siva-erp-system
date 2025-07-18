import 'package:flutter/material.dart';
import '../models/lifting_equipment.dart';
import '../services/lifting_service.dart';
import '../services/api_service.dart';

class CraneSelectionScreen extends StatefulWidget {
  final LiftingCalculation calculationRequest;
  final LiftingCalculationResult calculationResult;

  const CraneSelectionScreen({
    super.key,
    required this.calculationRequest,
    required this.calculationResult,
  });

  @override
  State<CraneSelectionScreen> createState() => _CraneSelectionScreenState();
}

class _CraneSelectionScreenState extends State<CraneSelectionScreen> {
  final LiftingService _liftingService = LiftingService(ApiService());
  List<LiftingEquipment> _availableCranes = [];
  List<LiftingEquipment> _recommendedCranes = [];
  LiftingEquipment? _selectedCrane;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAvailableCranes();
  }

  Future<void> _loadAvailableCranes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final equipment = await _liftingService.getEquipment(equipmentType: 'crane');
      _availableCranes = equipment;
      _recommendedCranes = _getRecommendedCranes(equipment);
    } catch (e) {
      _errorMessage = 'Error cargando grúas: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<LiftingEquipment> _getRecommendedCranes(List<LiftingEquipment> cranes) {
    final requiredCapacity = widget.calculationResult.totalWeight;
    final requiredReach = widget.calculationRequest.loadDimensions.height;

    return cranes.where((crane) {
      // Verificar capacidad
      if (crane.maxCapacity < requiredCapacity) return false;
      
      // Verificar alcance
      if (crane.maxHeight < requiredReach) return false;
      
      // Verificar disponibilidad
      if (crane.status != 'available') return false;
      
      return true;
    }).toList()
      ..sort((a, b) => a.maxCapacity.compareTo(b.maxCapacity));
  }

  Color _getCraneStatusColor(LiftingEquipment crane) {
    if (crane.status != 'available') return Colors.red;
    if (_recommendedCranes.contains(crane)) return Colors.green;
    return Colors.orange;
  }

  String _getCraneStatusText(LiftingEquipment crane) {
    if (crane.status != 'available') return 'No disponible';
    if (_recommendedCranes.contains(crane)) return 'Recomendada';
    return 'Disponible';
  }

  Widget _buildCraneCard(LiftingEquipment crane) {
    final isRecommended = _recommendedCranes.contains(crane);
    final isSelected = _selectedCrane?.id == crane.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      elevation: isSelected ? 4.0 : 2.0,
      color: isSelected ? Colors.blue.shade50 : null,
      child: InkWell(
        onTap: crane.status == 'available'
            ? () {
                setState(() {
                  _selectedCrane = crane;
                });
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Icono de grúa
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getCraneStatusColor(crane).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.precision_manufacturing,
                  color: _getCraneStatusColor(crane),
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              
              // Información de la grúa
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          crane.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getCraneStatusColor(crane),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getCraneStatusText(crane),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (isRecommended)
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Modelo: ${crane.model}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Especificaciones
                    Row(
                      children: [
                        _buildSpec('Capacidad', '${crane.maxCapacity} kg'),
                        const SizedBox(width: 16),
                        _buildSpec('Altura', '${crane.maxHeight} m'),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Indicador de selección
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: Colors.blue,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpec(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculationSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen del Cálculo',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildSummaryItem(
                'Peso Total',
                '${widget.calculationResult.totalWeight.toStringAsFixed(0)} kg',
              ),
              const SizedBox(width: 16),
              _buildSummaryItem(
                'Altura',
                '${widget.calculationRequest.loadDimensions.height.toStringAsFixed(1)} m',
              ),
              const SizedBox(width: 16),
              _buildSummaryItem(
                'Factor de Seguridad',
                widget.calculationResult.safetyFactor.toStringAsFixed(2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Future<void> _createLiftingPlan() async {
    if (_selectedCrane == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final plan = LiftingPlan(
        title: 'Plan de Izaje - ${DateTime.now().toIso8601String().split('T')[0]}',
        description: 'Plan generado automáticamente',
        calculationId: 1, // Temporal
        equipmentId: int.parse(_selectedCrane!.id),
        status: 'draft',
        createdAt: DateTime.now(),
      );

      await _liftingService.createPlan(plan);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Plan de izaje creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creando plan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selección de Grúa'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          if (_selectedCrane != null)
            TextButton(
              onPressed: _isLoading ? null : _createLiftingPlan,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear Plan'),
            ),
        ],
      ),
      body: _isLoading && _availableCranes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAvailableCranes,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Resumen del cálculo
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _buildCalculationSummary(),
                    ),
                    
                    // Lista de grúas
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Grúas recomendadas
                            if (_recommendedCranes.isNotEmpty) ...[
                              const Text(
                                'Grúas Recomendadas',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._recommendedCranes.map(_buildCraneCard),
                              const SizedBox(height: 16),
                            ],
                            
                            // Otras grúas disponibles
                            const Text(
                              'Otras Grúas Disponibles',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: ListView(
                                children: _availableCranes
                                    .where((crane) => !_recommendedCranes.contains(crane))
                                    .map(_buildCraneCard)
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: _selectedCrane != null
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.3),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Grúa Seleccionada:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          _selectedCrane!.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _createLiftingPlan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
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
                        : const Text('Crear Plan'),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
