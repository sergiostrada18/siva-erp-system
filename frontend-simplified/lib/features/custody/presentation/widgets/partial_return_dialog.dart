import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/custody.dart';
import '../bloc/custody_bloc.dart';
import '../bloc/custody_event.dart';
import '../bloc/custody_state.dart';

class PartialReturnDialog extends StatefulWidget {
  final Custody custody;

  const PartialReturnDialog({
    super.key,
    required this.custody,
  });

  @override
  State<PartialReturnDialog> createState() => _PartialReturnDialogState();
}

class _PartialReturnDialogState extends State<PartialReturnDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final List<String> _selectedAssetCodes = [];
  final Map<String, String> _assetConditions = {};

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustodyBloc, CustodyState>(
      listener: (context, state) {
        if (state is CustodyOperationSuccess) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is CustodyError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSelectionButtons(),
                        const SizedBox(height: 16),
                        _buildAssetsList(),
                        const SizedBox(height: 24),
                        _buildNotesField(),
                      ],
                    ),
                  ),
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.assignment_return,
              color: Colors.orange[700],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Devolución Parcial',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  'Resguardo ${widget.custody.custodyId}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionButtons() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Selecciona los activos a devolver:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_selectedAssetCodes.length} seleccionados',
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _selectAll,
                  icon: const Icon(Icons.select_all, size: 16),
                  label: const Text('Seleccionar Todos'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _clearSelection,
                  icon: const Icon(Icons.clear_all, size: 16),
                  label: const Text('Limpiar'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetsList() {
    final activeAssets = widget.custody.assetsDetail
        .where((asset) => asset.status == AssetCustodyStatus.active)
        .toList();

    if (activeAssets.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'No hay activos activos para devolver',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activos Disponibles',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeAssets.length,
              itemBuilder: (context, index) {
                final asset = activeAssets[index];
                final isSelected = _selectedAssetCodes.contains(asset.assetCode);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? Colors.orange[300]! : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isSelected ? Colors.orange[50] : Colors.grey[50],
                  ),
                  child: CheckboxListTile(
                    value: isSelected,
                    onChanged: (checked) => _toggleAssetSelection(asset.assetCode, checked),
                    title: Text(
                      asset.assetName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Código: ${asset.assetCode}'),
                        Text('Tipo: ${asset.assetType}'),
                        if (isSelected) ...[
                          const SizedBox(height: 8),
                          TextFormField(
                            initialValue: _assetConditions[asset.assetCode] ?? '',
                            decoration: const InputDecoration(
                              labelText: 'Condición de devolución',
                              hintText: 'Ej: Buenas condiciones',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (value) {
                              _assetConditions[asset.assetCode] = value;
                            },
                          ),
                        ],
                      ],
                    ),
                    secondary: Icon(
                      _getAssetIcon(asset.assetType),
                      color: isSelected ? Colors.orange[700] : Colors.grey[600],
                    ),
                    activeColor: Colors.orange[700],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notas Generales de Devolución',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas Adicionales',
                hintText: 'Observaciones generales sobre la devolución',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return BlocBuilder<CustodyBloc, CustodyState>(
      builder: (context, state) {
        final isLoading = state is CustodyLoading;
        final hasSelection = _selectedAssetCodes.isNotEmpty;
        
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading || !hasSelection ? null : _processPartialReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[600],
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Devolver ${_selectedAssetCodes.length} activos'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _selectAll() {
    final activeAssets = widget.custody.assetsDetail
        .where((asset) => asset.status == AssetCustodyStatus.active)
        .toList();
    
    setState(() {
      _selectedAssetCodes.clear();
      _selectedAssetCodes.addAll(activeAssets.map((asset) => asset.assetCode));
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedAssetCodes.clear();
      _assetConditions.clear();
    });
  }

  void _toggleAssetSelection(String assetCode, bool? selected) {
    setState(() {
      if (selected == true) {
        _selectedAssetCodes.add(assetCode);
      } else {
        _selectedAssetCodes.remove(assetCode);
        _assetConditions.remove(assetCode);
      }
    });
  }

  IconData _getAssetIcon(String assetType) {
    switch (assetType.toLowerCase()) {
      case 'herramienta':
        return Icons.build;
      case 'equipo':
        return Icons.precision_manufacturing;
      case 'vehiculo':
        return Icons.directions_car;
      case 'equipo_computo':
        return Icons.computer;
      case 'mobiliario':
        return Icons.chair;
      default:
        return Icons.inventory_2;
    }
  }

  void _processPartialReturn() {
    if (!_formKey.currentState!.validate() || _selectedAssetCodes.isEmpty) {
      return;
    }

    // Por ahora, simplemente usamos ReturnAssets con los códigos seleccionados
    // En una implementación completa, necesitaríamos un evento específico para devolución parcial
    context.read<CustodyBloc>().add(
      ReturnAssets(
        widget.custody.custodyId,
        _selectedAssetCodes,
        returnConditions: _assetConditions,
        returnNotes: _notesController.text.isNotEmpty ? _notesController.text : null,
      ),
    );
  }
}
