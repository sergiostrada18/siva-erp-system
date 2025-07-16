import 'package:flutter/material.dart';
import '../utils/navigation_service.dart';

class ItMaintenanceScreen extends StatefulWidget {
  const ItMaintenanceScreen({super.key});

  @override
  State<ItMaintenanceScreen> createState() => _ItMaintenanceScreenState();
}

class _ItMaintenanceScreenState extends State<ItMaintenanceScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('It Maintenance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigationService.pop(context),
        ),
      ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.construction, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Pantalla en construcción',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Esta funcionalidad estará disponible pronto',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
    );
  }
}
