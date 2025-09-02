import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/asset_photo_provider.dart';
import '../models/asset_extensions.dart';
import 'dart:io';

class AssetPhotoUploadDialog extends StatefulWidget {
  final String assetId;

  const AssetPhotoUploadDialog({
    Key? key,
    required this.assetId,
  }) : super(key: key);

  @override
  State<AssetPhotoUploadDialog> createState() => _AssetPhotoUploadDialogState();
}

class _AssetPhotoUploadDialogState extends State<AssetPhotoUploadDialog> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCategory = 'general';
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.add_a_photo, color: Colors.blue),
          SizedBox(width: 8),
          Text('Agregar Foto al Activo'),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categoría
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Categoría de la foto',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General')),
                DropdownMenuItem(value: 'front', child: Text('Vista Frontal')),
                DropdownMenuItem(value: 'back', child: Text('Vista Trasera')),
                DropdownMenuItem(value: 'side', child: Text('Vista Lateral')),
                DropdownMenuItem(value: 'serial', child: Text('Número de Serie')),
                DropdownMenuItem(value: 'damage', child: Text('Daños')),
                DropdownMenuItem(value: 'detail', child: Text('Detalle')),
                DropdownMenuItem(value: 'installation', child: Text('Instalación')),
              ],
              onChanged: _isUploading ? null : (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            
            // Descripción
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              enabled: !_isUploading,
            ),
            const SizedBox(height: 24),
            
            // Botones de acción
            Row(
              children: [
                // Cámara (solo en móviles)
                if (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _takePhoto,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Cámara'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                
                if (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
                  const SizedBox(width: 8),
                
                // Galería
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isUploading ? null : _pickFromGallery,
                    icon: const Icon(Icons.photo_library),
                    label: Text(kIsWeb ? 'Seleccionar' : 'Galería'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }

  Future<void> _takePhoto() async {
    try {
      // Verificar permisos de cámara
      if (await _checkCameraPermission()) {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1920,
          maxHeight: 1080,
        );
        
        if (image != null) {
          await _uploadImage(image);
        }
      }
    } catch (e) {
      _showError('Error al tomar foto: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      if (kIsWeb) {
        // Para web, usar FilePicker
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );
        
        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          await _uploadFile(file);
        }
      } else {
        // Para móviles, usar ImagePicker
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1920,
          maxHeight: 1080,
        );
        
        if (image != null) {
          await _uploadImage(image);
        }
      }
    } catch (e) {
      _showError('Error al seleccionar imagen: $e');
    }
  }

  Future<void> _uploadImage(XFile image) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final photoProvider = Provider.of<AssetPhotoProvider>(context, listen: false);
      
      final success = await photoProvider.uploadPhotoFromCamera(
        assetId: widget.assetId,
        file: image,
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        category: _selectedCategory,
      );

      if (success) {
        Navigator.of(context).pop(true);
        _showSuccess('Foto subida exitosamente');
      } else {
        _showError(photoProvider.error ?? 'Error al subir la foto');
      }
    } catch (e) {
      _showError('Error al subir la foto: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _uploadFile(PlatformFile file) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final photoProvider = Provider.of<AssetPhotoProvider>(context, listen: false);
      
      final success = await photoProvider.uploadPhotoFromFile(
        assetId: widget.assetId,
        file: file,
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        category: _selectedCategory,
      );

      if (success) {
        Navigator.of(context).pop(true);
        _showSuccess('Foto subida exitosamente');
      } else {
        _showError(photoProvider.error ?? 'Error al subir la foto');
      }
    } catch (e) {
      _showError('Error al subir la foto: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<bool> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }
    return status.isGranted;
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}

// Widget para mostrar la galería de fotos
class AssetPhotoGallery extends StatelessWidget {
  final String assetId;

  const AssetPhotoGallery({
    Key? key,
    required this.assetId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AssetPhotoProvider>(
      builder: (context, photoProvider, child) {
        if (photoProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (photoProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error al cargar fotos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(photoProvider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => photoProvider.loadAssetPhotos(assetId),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final photos = photoProvider.photos;
        
        if (photos.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No hay fotos del activo',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Agrega fotos para documentar el activo',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: photos.length,
          itemBuilder: (context, index) {
            final photo = photos[index];
            return _buildPhotoCard(context, photo, photoProvider);
          },
        );
      },
    );
  }

  Widget _buildPhotoCard(BuildContext context, AssetPhoto photo, AssetPhotoProvider photoProvider) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Imagen
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
            ),
            child: photo.thumbnailUrl != null
                ? Image.network(
                    photo.thumbnailUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image, size: 32);
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                  )
                : const Icon(Icons.image, size: 32),
          ),
          
          // Overlay con información
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (photo.description != null)
                    Text(
                      photo.description!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    photo.category,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Botón de eliminar
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.delete, color: Colors.white, size: 16),
                onPressed: () => _confirmDelete(context, photo, photoProvider),
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                padding: const EdgeInsets.all(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AssetPhoto photo, AssetPhotoProvider photoProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Foto'),
        content: const Text('¿Estás seguro de que quieres eliminar esta foto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final success = await photoProvider.deletePhoto(
                assetId: assetId,
                photoId: photo.id,
              );
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Foto eliminada exitosamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al eliminar foto: ${photoProvider.error}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
