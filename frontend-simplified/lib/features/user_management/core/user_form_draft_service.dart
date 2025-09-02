// 🏗️ Clean Architecture - User Management Module
// 📁 Core Layer - Draft Service para preservar datos del formulario

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio para guardar y recuperar borradores de formularios
/// Evita que el usuario pierda datos cuando hay errores
class UserFormDraftService {
  static const String _draftKeyPrefix = 'user_form_draft_';
  static const String _createDraftKey = '${_draftKeyPrefix}create';
  static const String _editDraftKey = '${_draftKeyPrefix}edit_';

  /// Guarda un borrador de creación de usuario
  static Future<void> saveCreateUserDraft(UserFormDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final draftJson = json.encode(draft.toJson());
    await prefs.setString(_createDraftKey, draftJson);
    print('💾 Borrador de creación guardado');
  }

  /// Guarda un borrador de edición de usuario
  static Future<void> saveEditUserDraft(String userId, UserFormDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final draftJson = json.encode(draft.toJson());
    await prefs.setString('$_editDraftKey$userId', draftJson);
    print('💾 Borrador de edición guardado para usuario: $userId');
  }

  /// Recupera un borrador de creación de usuario
  static Future<UserFormDraft?> getCreateUserDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draftJson = prefs.getString(_createDraftKey);
    
    if (draftJson != null) {
      try {
        final draftMap = json.decode(draftJson) as Map<String, dynamic>;
        print('📂 Borrador de creación recuperado');
        return UserFormDraft.fromJson(draftMap);
      } catch (e) {
        print('❌ Error al recuperar borrador de creación: $e');
        return null;
      }
    }
    return null;
  }

  /// Recupera un borrador de edición de usuario
  static Future<UserFormDraft?> getEditUserDraft(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final draftJson = prefs.getString('$_editDraftKey$userId');
    
    if (draftJson != null) {
      try {
        final draftMap = json.decode(draftJson) as Map<String, dynamic>;
        print('📂 Borrador de edición recuperado para usuario: $userId');
        return UserFormDraft.fromJson(draftMap);
      } catch (e) {
        print('❌ Error al recuperar borrador de edición: $e');
        return null;
      }
    }
    return null;
  }

  /// Elimina el borrador de creación (después de éxito)
  static Future<void> clearCreateUserDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_createDraftKey);
    print('🗑️ Borrador de creación eliminado');
  }

  /// Elimina el borrador de edición (después de éxito)
  static Future<void> clearEditUserDraft(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_editDraftKey$userId');
    print('🗑️ Borrador de edición eliminado para usuario: $userId');
  }

  /// Elimina todos los borradores
  static Future<void> clearAllDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith(_draftKeyPrefix));
    
    for (final key in keys) {
      await prefs.remove(key);
    }
    print('🗑️ Todos los borradores eliminados');
  }

  /// Guarda borrador automáticamente cada cierto tiempo
  static Future<void> autoSaveDraft(UserFormDraft draft, {String? userId}) async {
    if (userId != null) {
      await saveEditUserDraft(userId, draft);
    } else {
      await saveCreateUserDraft(draft);
    }
  }
}

/// Modelo para representar un borrador del formulario de usuario
class UserFormDraft {
  final String fullName;
  final String email;
  final String phoneNumber;
  final String department;
  final String password;
  final String confirmPassword;
  final String role;
  final String status;
  final DateTime savedAt;

  const UserFormDraft({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.department,
    required this.password,
    required this.confirmPassword,
    required this.role,
    required this.status,
    required this.savedAt,
  });

  /// Convierte el borrador a JSON para almacenamiento
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'department': department,
      'password': password,
      'confirmPassword': confirmPassword,
      'role': role,
      'status': status,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  /// Crea un borrador desde JSON
  static UserFormDraft fromJson(Map<String, dynamic> json) {
    return UserFormDraft(
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      department: json['department'] ?? '',
      password: json['password'] ?? '',
      confirmPassword: json['confirmPassword'] ?? '',
      role: json['role'] ?? 'employee',
      status: json['status'] ?? 'active',
      savedAt: DateTime.parse(json['savedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  /// Crea una copia del borrador con campos actualizados
  UserFormDraft copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? department,
    String? password,
    String? confirmPassword,
    String? role,
    String? status,
  }) {
    return UserFormDraft(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      department: department ?? this.department,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      role: role ?? this.role,
      status: status ?? this.status,
      savedAt: DateTime.now(), // Actualizar timestamp
    );
  }

  /// Verifica si el borrador está vacío
  bool get isEmpty {
    return fullName.isEmpty &&
           email.isEmpty &&
           phoneNumber.isEmpty &&
           department.isEmpty &&
           password.isEmpty;
  }

  /// Verifica si el borrador es reciente (menos de 24 horas)
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(savedAt);
    return difference.inHours < 24;
  }

  @override
  String toString() {
    return 'UserFormDraft(fullName: $fullName, email: $email, savedAt: $savedAt)';
  }
}
