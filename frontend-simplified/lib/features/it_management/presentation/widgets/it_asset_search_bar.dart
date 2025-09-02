// 🔍 IT Management Module - IT Asset Search Bar Widget
// Barra de búsqueda para activos IT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/it_asset_cubit.dart';

class ITAssetSearchBar extends StatefulWidget {
  const ITAssetSearchBar({Key? key}) : super(key: key);

  @override
  State<ITAssetSearchBar> createState() => _ITAssetSearchBarState();
}

class _ITAssetSearchBarState extends State<ITAssetSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _isExpanded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'Buscar activos (nombre, modelo, marca, serie...)',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        onChanged: (value) {
                          context.read<ITAssetCubit>().searchAssets(value);
                        },
                        onTap: () {
                          setState(() {
                            _isExpanded = true;
                          });
                        },
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          context.read<ITAssetCubit>().searchAssets('');
                          setState(() {
                            _isExpanded = false;
                          });
                        },
                        tooltip: 'Limpiar búsqueda',
                      ),
                  ],
                ),
                
                if (_isExpanded) ...[
                  const Divider(),
                  _buildQuickFilters(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filtros rápidos:',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _buildQuickFilterChip(
              'Computadoras',
              {'type': 'ITAssetType.computer'},
              Icons.desktop_windows,
              Colors.blue,
            ),
            _buildQuickFilterChip(
              'Laptops',
              {'type': 'ITAssetType.laptop'},
              Icons.laptop,
              Colors.green,
            ),
            _buildQuickFilterChip(
              'Servidores',
              {'type': 'ITAssetType.server'},
              Icons.dns,
              Colors.red,
            ),
            _buildQuickFilterChip(
              'Asignados',
              {'assigned': true},
              Icons.person,
              Colors.orange,
            ),
            _buildQuickFilterChip(
              'Disponibles',
              {'assigned': false},
              Icons.check_circle,
              Colors.teal,
            ),
            _buildQuickFilterChip(
              'Garantía vencida',
              {'warrantyExpired': true},
              Icons.warning,
              Colors.amber,
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _isExpanded = false;
                });
              },
              child: const Text('Ocultar'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickFilterChip(
    String label,
    Map<String, dynamic> filter,
    IconData icon,
    Color color,
  ) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        if (selected) {
          context.read<ITAssetCubit>().applyFilters(filter);
        } else {
          context.read<ITAssetCubit>().clearFilters();
        }
      },
      selected: false, // TODO: Implementar estado del filtro
    );
  }
}
