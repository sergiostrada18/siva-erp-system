import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Utilidad para inicializar el usuario con rol de administrador
class AdminInitializer {
  static Future<void> initializeAdminUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Forzar el rol de administrador
      await prefs.setString('user_role', 'admin');
      await prefs.setString('user_name', 'Administrador');
      await prefs.setString('user_email', 'admin@erp.com');
      
      debugPrint('✅ Usuario administrador inicializado correctamente');
    } catch (e) {
      debugPrint('❌ Error al inicializar usuario administrador: $e');
    }
  }
  
  static Future<void> clearUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_email');
      await prefs.remove('user_name');
      await prefs.remove('user_role');
      
      debugPrint('🧹 Datos de usuario eliminados');
    } catch (e) {
      debugPrint('❌ Error al eliminar datos de usuario: $e');
    }
  }
}
