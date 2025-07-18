// 🎈 IT Management Module - IT Asset Floating Actions Widget
// Botones flotantes para acciones rápidas

import 'package:flutter/material.dart';

class ITAssetFloatingActions extends StatelessWidget {
  const ITAssetFloatingActions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: "add_asset",
          onPressed: () {
            // TODO: Navegar a formulario de creación
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Formulario de creación en desarrollo...'),
              ),
            );
          },
          tooltip: 'Agregar activo',
          child: const Icon(Icons.add),
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: "sync_assets",
          onPressed: () {
            // TODO: Implementar sincronización
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Función de sincronización en desarrollo...'),
              ),
            );
          },
          mini: true,
          tooltip: 'Sincronizar',
          backgroundColor: Colors.blue,
          child: const Icon(Icons.sync, size: 20),
        ),
      ],
    );
  }
}
