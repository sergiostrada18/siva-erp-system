import 'package:flutter/material.dart';
import '../models/lifting_equipment.dart';
import '../services/lifting_service.dart';
import '../services/api_service.dart';

class LiftingEquipmentManagementScreen extends StatefulWidget {
  const LiftingEquipmentManagementScreen({super.key});

  @override
  State<LiftingEquipmentManagementScreen> createState() => _LiftingEquipmentManagementScreenState();
}

class _LiftingEquipmentManagementScreenState extends State<LiftingEquipmentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final LiftingService _liftingService = LiftingService(ApiService());

  List<LiftingEquipment> _equipment = [];
  List<LiftingAccessory> _accessories = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Datos de ejemplo para equipos de izaje
      _equipment = [
        LiftingEquipment(
          id: '1',
          name: 'Grúa Torre GH-200',
          equipmentType: 'tower_crane',
          manufacturer: 'Crane Industries',
          model: 'GH-200',
          serialNumber: 'TGH-200-001',
          maxCapacity: 20000,
          minRadius: 5.0,
          maxRadius: 60.0,
          maxHeight: 45.0,
          capacityCurve: {
            '5.0': 20000.0,
            '20.0': 15000.0,
            '40.0': 8000.0,
            '60.0': 5000.0,
          },
          status: 'available',
          location: 'Zona A - Construcción',
          lastInspection: DateTime.now().subtract(const Duration(days: 30)),
          nextInspection: DateTime.now().add(const Duration(days: 335)),
          certificationNumber: 'CERT-2024-001',
          certificationExpiry: DateTime.now().add(const Duration(days: 365)),
          createdAt: DateTime.now().subtract(const Duration(days: 365)),
          updatedAt: DateTime.now(),
          isActive: true,
        ),
        LiftingEquipment(
          id: '2',
          name: 'Grúa Móvil GM-150',
          equipmentType: 'mobile_crane',
          manufacturer: 'Mobile Cranes Co.',
          model: 'GM-150',
          serialNumber: 'MGM-150-002',
          maxCapacity: 15000,
          minRadius: 3.0,
          maxRadius: 40.0,
          maxHeight: 30.0,
          capacityCurve: {
            '3.0': 15000.0,
            '15.0': 12000.0,
            '25.0': 8000.0,
            '40.0': 4000.0,
          },
          status: 'in_use',
          location: 'Zona B - Montaje',
          lastInspection: DateTime.now().subtract(const Duration(days: 15)),
          nextInspection: DateTime.now().add(const Duration(days: 350)),
          certificationNumber: 'CERT-2024-002',
          certificationExpiry: DateTime.now().add(const Duration(days: 330)),
          createdAt: DateTime.now().subtract(const Duration(days: 300)),
          updatedAt: DateTime.now(),
          isActive: true,
        ),
        LiftingEquipment(
          id: '3',
          name: 'Polipasto Eléctrico PE-10',
          equipmentType: 'electric_hoist',
          manufacturer: 'Electric Hoists Ltd.',
          model: 'PE-10',
          serialNumber: 'EPE-10-003',
          maxCapacity: 10000,
          minRadius: 0.0,
          maxRadius: 0.0,
          maxHeight: 12.0,
          status: 'maintenance',
          location: 'Taller de Mantenimiento',
          lastInspection: DateTime.now().subtract(const Duration(days: 60)),
          nextInspection: DateTime.now().add(const Duration(days: 305)),
          certificationNumber: 'CERT-2024-003',
          certificationExpiry: DateTime.now().add(const Duration(days: 280)),
          createdAt: DateTime.now().subtract(const Duration(days: 200)),
          updatedAt: DateTime.now(),
          isActive: true,
        ),
      ];

      // Datos de ejemplo para accesorios
      _accessories = [
        LiftingAccessory(
          id: 1,
          name: 'Eslinga de Cadena 2T',
          accessoryType: 'chain_sling',
          material: 'Steel Grade 80',
          diameter: 8.0,
          length: 3.0,
          workingLoadLimit: 2000,
          breakingStrength: 8000,
          weight: 15.5,
          angleFactors: {
            '90': 1.0,
            '60': 0.87,
            '45': 0.71,
            '30': 0.50,
          },
          status: 'available',
          lastInspection: DateTime.now().subtract(const Duration(days: 20)),
          nextInspection: DateTime.now().add(const Duration(days: 345)),
        ),
        LiftingAccessory(
          id: 2,
          name: 'Gancho de Seguridad 5T',
          accessoryType: 'safety_hook',
          material: 'Forged Steel',
          diameter: 20.0,
          length: 0.3,
          workingLoadLimit: 5000,
          breakingStrength: 20000,
          weight: 2.8,
          status: 'available',
          lastInspection: DateTime.now().subtract(const Duration(days: 45)),
          nextInspection: DateTime.now().add(const Duration(days: 320)),
        ),
        LiftingAccessory(
          id: 3,
          name: 'Eslinga Textil 1T',
          accessoryType: 'textile_sling',
          material: 'Polyester',
          length: 2.0,
          workingLoadLimit: 1000,
          breakingStrength: 6000,
          weight: 0.8,
          angleFactors: {
            '90': 1.0,
            '60': 0.87,
            '45': 0.71,
            '30': 0.50,
          },
          status: 'in_use',
          lastInspection: DateTime.now().subtract(const Duration(days: 10)),
          nextInspection: DateTime.now().add(const Duration(days: 355)),
        ),
      ];

      setState(() {
        // Datos cargados exitosamente
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando datos: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildEquipmentCard(LiftingEquipment equipment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: equipment.status == 'available' ? Colors.green.shade100 : Colors.red.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.precision_manufacturing,
            color: equipment.status == 'available' ? Colors.green : Colors.red,
            size: 28,
          ),
        ),
        title: Text(
          equipment.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tipo: ${equipment.equipmentType}'),
            Text('Modelo: ${equipment.model ?? 'N/A'}'),
            Text('Capacidad: ${equipment.maxCapacity.toStringAsFixed(0)} kg'),
            Text('Estado: ${equipment.status}'),
            if (equipment.location != null) Text('Ubicación: ${equipment.location}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                // TODO: Implementar edición
                break;
              case 'delete':
                // TODO: Implementar eliminación
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessoryCard(LiftingAccessory accessory) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.build,
            color: Colors.blue,
            size: 28,
          ),
        ),
        title: Text(
          accessory.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Material: ${accessory.material ?? 'N/A'}'),
            Text('Capacidad: ${accessory.workingLoadLimit} kg'),
            Text('Longitud: ${accessory.length} m'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                // TODO: Implementar edición
                break;
              case 'delete':
                // TODO: Implementar eliminación
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Equipos de Izaje'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Equipos'),
            Tab(text: 'Accesorios'),
          ],
        ),
      ),
      body: _isLoading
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
                        onPressed: _loadData,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab de Equipos
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Equipos (${_equipment.length})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: Implementar agregar equipo
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Agregar Equipo'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              itemCount: _equipment.length,
                              itemBuilder: (context, index) => _buildEquipmentCard(_equipment[index]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Tab de Accesorios
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Accesorios (${_accessories.length})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: Implementar agregar accesorio
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Agregar Accesorio'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              itemCount: _accessories.length,
                              itemBuilder: (context, index) => _buildAccessoryCard(_accessories[index]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implementar agregar elemento según tab activo
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
