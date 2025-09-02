import 'package:flutter/material.dart';
import '../utils/navigation_service.dart';

class CustodyAssignScreen extends StatefulWidget {
  const CustodyAssignScreen({super.key});

  @override
  State<CustodyAssignScreen> createState() => _CustodyAssignScreenState();
}

class _CustodyAssignScreenState extends State<CustodyAssignScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Custody Assign'),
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
