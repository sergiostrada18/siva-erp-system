import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

/// Utility class for file operations
class FileUtils {
  static final ImagePicker _imagePicker = ImagePicker();

  /// Pick image from gallery
  static Future<XFile?> pickImageFromGallery() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      return await _imagePicker.pickImage(source: ImageSource.gallery);
    }
    return null;
  }

  /// Pick image from camera
  static Future<XFile?> pickImageFromCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      return await _imagePicker.pickImage(source: ImageSource.camera);
    }
    return null;
  }

  /// Pick multiple images
  static Future<List<XFile>> pickMultipleImages() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      return await _imagePicker.pickMultiImage();
    }
    return [];
  }

  /// Pick file
  static Future<FilePickerResult?> pickFile({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    final status = await Permission.storage.request();
    if (status.isGranted) {
      return await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );
    }
    return null;
  }

  /// Pick multiple files
  static Future<FilePickerResult?> pickMultipleFiles({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    final status = await Permission.storage.request();
    if (status.isGranted) {
      return await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: true,
      );
    }
    return null;
  }

  /// Get file extension
  static String getFileExtension(String fileName) {
    return fileName.split('.').last.toLowerCase();
  }

  /// Check if file is image
  static bool isImage(String fileName) {
    final extension = getFileExtension(fileName);
    return AppConstants.supportedImageTypes.contains(extension);
  }

  /// Check if file is document
  static bool isDocument(String fileName) {
    final extension = getFileExtension(fileName);
    return AppConstants.supportedDocumentTypes.contains(extension);
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    int suffixIndex = 0;
    double size = bytes.toDouble();

    while (size >= 1024 && suffixIndex < suffixes.length - 1) {
      size /= 1024;
      suffixIndex++;
    }

    return '${size.toStringAsFixed(2)} ${suffixes[suffixIndex]}';
  }

  /// Check if file size is valid
  static bool isValidFileSize(int bytes) {
    return bytes <= AppConstants.maxFileSize;
  }

  /// Get file type icon
  static String getFileTypeIcon(String fileName) {
    final extension = getFileExtension(fileName);
    
    if (AppConstants.supportedImageTypes.contains(extension)) {
      return 'assets/icons/image.svg';
    } else if (extension == 'pdf') {
      return 'assets/icons/pdf.svg';
    } else if (['doc', 'docx'].contains(extension)) {
      return 'assets/icons/word.svg';
    } else if (['xls', 'xlsx'].contains(extension)) {
      return 'assets/icons/excel.svg';
    } else {
      return 'assets/icons/file.svg';
    }
  }
}

/// Utility class for validation
class ValidationUtils {
  /// Validate email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.emailRequired;
    }
    
    if (!value.contains('@') || !value.contains('.')) {
      return ErrorMessages.invalidEmail;
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return ErrorMessages.invalidEmail;
    }
    
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.passwordRequired;
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return ErrorMessages.passwordTooShort;
    }
    
    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
          ? '$fieldName es requerido'
          : ErrorMessages.fieldRequired;
    }
    return null;
  }

  /// Validate phone number
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'El teléfono es requerido';
    }
    
    final phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s-()]'), ''))) {
      return 'Número de teléfono inválido';
    }
    
    return null;
  }

  /// Validate numeric
  static String? validateNumeric(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null 
          ? '$fieldName es requerido'
          : ErrorMessages.fieldRequired;
    }
    
    if (double.tryParse(value) == null) {
      return fieldName != null 
          ? '$fieldName debe ser un número válido'
          : 'Debe ser un número válido';
    }
    
    return null;
  }

  /// Validate positive number
  static String? validatePositiveNumber(String? value, [String? fieldName]) {
    final numericValidation = validateNumeric(value, fieldName);
    if (numericValidation != null) return numericValidation;
    
    final number = double.parse(value!);
    if (number <= 0) {
      return fieldName != null 
          ? '$fieldName debe ser mayor a cero'
          : 'Debe ser mayor a cero';
    }
    
    return null;
  }
}

/// Utility class for formatting
class FormatUtils {
  /// Format currency
  static String formatCurrency(double amount, [String symbol = '\$']) {
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  /// Format date
  static String formatDate(DateTime date, [String pattern = 'dd/MM/yyyy']) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    
    return pattern
        .replaceAll('dd', day)
        .replaceAll('MM', month)
        .replaceAll('yyyy', year);
  }

  /// Format phone number
  static String formatPhone(String phone) {
    // Remove all non-numeric characters
    final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    }
    
    return phone;
  }

  /// Format percentage
  static String formatPercentage(double value, [int decimals = 1]) {
    return '${(value * 100).toStringAsFixed(decimals)}%';
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    return FileUtils.formatFileSize(bytes);
  }
}