// Parts Inventory Card Widget following Clean Architecture principles
// Single Responsibility: Display asset parts inventory and management

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/logistics_asset.dart';

class PartsInventoryCard extends StatelessWidget {
  final LogisticsAsset asset;

  const PartsInventoryCard({super.key, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Resumen de Inventario
        _buildInventorySummaryCard(),
        const SizedBox(height: 16),
        // Lista de Partes
        _buildPartsListCard(),
      ],
    );
  }

  Widget _buildInventorySummaryCard() {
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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.inventory,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Inventario de Partes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total de Partes',
                  '24',
                  Colors.blue,
                  Icons.widgets,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Stock Bajo',
                  '3',
                  Colors.orange,
                  Icons.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Sin Stock',
                  '1',
                  Colors.red,
                  Icons.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Valor Total',
                  '\$45,200',
                  Colors.green,
                  Icons.attach_money,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartsListCard() {
    final parts = [
      {
        'id': 'P001',
        'nombre': 'Filtro de Aceite',
        'categoria': 'Filtros',
        'numeroDetParte': 'OF-1234',
        'stockActual': 15,
        'stockMinimo': 5,
        'stockMaximo': 30,
        'precio': 45.50,
        'proveedor': 'Repuestos García',
        'ultimaCompra': DateTime.now().subtract(const Duration(days: 30)),
        'ubicacion': 'A-01-15',
        'estado': 'Disponible',
      },
      {
        'id': 'P002',
        'nombre': 'Pastillas de Freno Delanteras',
        'categoria': 'Frenos',
        'numeroDetParte': 'BPF-5678',
        'stockActual': 2,
        'stockMinimo': 4,
        'stockMaximo': 20,
        'precio': 125.00,
        'proveedor': 'AutoPartes del Norte',
        'ultimaCompra': DateTime.now().subtract(const Duration(days: 60)),
        'ubicacion': 'B-02-08',
        'estado': 'Stock Bajo',
      },
      {
        'id': 'P003',
        'nombre': 'Correa de Distribución',
        'categoria': 'Motor',
        'numeroDetParte': 'TB-9012',
        'stockActual': 0,
        'stockMinimo': 2,
        'stockMaximo': 10,
        'precio': 280.00,
        'proveedor': 'Distribuidora Industrial',
        'ultimaCompra': DateTime.now().subtract(const Duration(days: 120)),
        'ubicacion': 'C-03-12',
        'estado': 'Sin Stock',
      },
      {
        'id': 'P004',
        'nombre': 'Aceite Motor 15W-40',
        'categoria': 'Lubricantes',
        'numeroDetParte': 'OIL-1540',
        'stockActual': 8,
        'stockMinimo': 6,
        'stockMaximo': 25,
        'precio': 75.00,
        'proveedor': 'Lubricantes Industriales',
        'ultimaCompra': DateTime.now().subtract(const Duration(days: 15)),
        'ubicacion': 'A-01-03',
        'estado': 'Disponible',
      },
      {
        'id': 'P005',
        'nombre': 'Batería 12V 70Ah',
        'categoria': 'Eléctrico',
        'numeroDetParte': 'BAT-1270',
        'stockActual': 3,
        'stockMinimo': 2,
        'stockMaximo': 8,
        'precio': 450.00,
        'proveedor': 'Baterías Monterrey',
        'ultimaCompra': DateTime.now().subtract(const Duration(days: 45)),
        'ubicacion': 'D-04-05',
        'estado': 'Disponible',
      },
    ];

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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: Colors.purple,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Lista de Partes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Filtrar partes
                    },
                    icon: const Icon(Icons.filter_list),
                    tooltip: 'Filtrar',
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Agregar nueva parte
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar Parte'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...parts.map((part) => _buildPartItem(part)).toList(),
        ],
      ),
    );
  }

  Widget _buildPartItem(Map<String, dynamic> part) {
    Color statusColor = _getStockStatusColor(part['estado']);
    bool isLowStock = part['stockActual'] <= part['stockMinimo'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLowStock ? Colors.orange.withValues(alpha: 0.5) : Colors.grey.withValues(alpha: 0.2),
          width: isLowStock ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      part['nombre'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${part['numeroDetParte']} • ${part['categoria']}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      part['estado'],
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${NumberFormat('#,##0.00').format(part['precio'])}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock Actual',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${part['stockActual']} unidades',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isLowStock ? Colors.orange : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rango',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${part['stockMinimo']} - ${part['stockMaximo']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ubicación',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        part['ubicacion'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.store, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                part['proveedor'],
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                'Última compra: ${DateFormat('dd/MM/yyyy').format(part['ultimaCompra'])}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          if (isLowStock) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  const Text(
                    'Stock por debajo del mínimo. Considera hacer un pedido.',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      // TODO: Crear orden de compra
                    },
                    child: const Text(
                      'Pedir',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStockStatusColor(String status) {
    switch (status) {
      case 'Disponible':
        return Colors.green;
      case 'Stock Bajo':
        return Colors.orange;
      case 'Sin Stock':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
