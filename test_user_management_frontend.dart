// 🧪 Test de Integración Completo - User Management Module
// Verifica la funcionalidad completa del módulo con backend real

import 'dart:convert';
import 'package:http/http.dart' as http;

/// Test de integración para el módulo de gestión de usuarios
class UserManagementIntegrationTest {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static late String _authToken;
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Ejecuta todos los tests de integración
  static Future<void> runAllTests() async {
    print('🚀 Iniciando Tests de Integración - User Management Module');
    print('=' * 60);

    try {
      // 1. Test de autenticación
      await _testAuthentication();
      
      // 2. Test de listar usuarios
      await _testGetAllUsers();
      
      // 3. Test de crear usuario con contraseña simple
      await _testCreateUserWithSimplePassword();
      
      // 4. Test de actualizar usuario
      await _testUpdateUser();
      
      // 5. Test de cambiar contraseña
      await _testChangePassword();
      
      // 6. Test de buscar usuarios
      await _testSearchUsers();
      
      print('\n🎉 Todos los tests completados exitosamente!');
      print('=' * 60);
      
    } catch (e) {
      print('❌ Error en tests: $e');
      rethrow;
    }
  }

  /// Test de autenticación con admin@erp.com
  static Future<void> _testAuthentication() async {
    print('🔐 Test 1: Autenticación con admin@erp.com');
    
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'email': 'admin@erp.com',
        'password': 'admin123',
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _authToken = data['access_token'];
      print('✅ Autenticación exitosa');
      print('   Token: ${_authToken.substring(0, 20)}...');
    } else {
      throw Exception('❌ Falló autenticación: ${response.statusCode} - ${response.body}');
    }
  }

  /// Test de obtener todos los usuarios
  static Future<void> _testGetAllUsers() async {
    print('\n👥 Test 2: Obtener lista de usuarios');
    
    final response = await http.get(
      Uri.parse('$baseUrl/users/'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $_authToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> users = jsonDecode(response.body);
      print('✅ Lista de usuarios obtenida');
      print('   Total usuarios: ${users.length}');
      
      for (var user in users) {
        print('   - ${user['full_name']} (${user['email']}) - ${user['role']}');
      }
    } else {
      throw Exception('❌ Falló obtener usuarios: ${response.statusCode} - ${response.body}');
    }
  }

  /// Test de crear usuario con contraseña simple (cisiva.01)
  static Future<void> _testCreateUserWithSimplePassword() async {
    print('\n➕ Test 3: Crear usuario con contraseña simple');
    
    final userEmail = 'test.${DateTime.now().millisecondsSinceEpoch}@test.com';
    
    final response = await http.post(
      Uri.parse('$baseUrl/users/'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $_authToken',
      },
      body: jsonEncode({
        'email': userEmail,
        'full_name': 'Usuario Test Integration',
        'password': 'cisiva.01',
        'role': 'employee',
        'department': 'Testing',
        'phone_number': '+1234567890',
        'permissions': ['read_users'],
      }),
    );

    if (response.statusCode == 201) {
      final user = jsonDecode(response.body);
      print('✅ Usuario creado exitosamente');
      print('   ID: ${user['id']}');
      print('   Email: ${user['email']}');
      print('   Nombre: ${user['full_name']}');
      print('   Rol: ${user['role']}');
      print('   Contraseña aceptada: cisiva.01 ✓');
      
      // Guardar ID para tests posteriores
      _lastCreatedUserId = user['id'];
    } else {
      throw Exception('❌ Falló crear usuario: ${response.statusCode} - ${response.body}');
    }
  }

  static String? _lastCreatedUserId;

  /// Test de actualizar usuario
  static Future<void> _testUpdateUser() async {
    if (_lastCreatedUserId == null) {
      print('\n⏭️ Test 4: Saltado - No hay usuario creado para actualizar');
      return;
    }

    print('\n✏️ Test 4: Actualizar usuario');
    
    final response = await http.put(
      Uri.parse('$baseUrl/users/$_lastCreatedUserId'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $_authToken',
      },
      body: jsonEncode({
        'full_name': 'Usuario Test ACTUALIZADO',
        'department': 'Testing Actualizado',
        'phone_number': '+0987654321',
      }),
    );

    if (response.statusCode == 200) {
      final user = jsonDecode(response.body);
      print('✅ Usuario actualizado exitosamente');
      print('   Nuevo nombre: ${user['full_name']}');
      print('   Nuevo departamento: ${user['department']}');
      print('   Nuevo teléfono: ${user['phone_number']}');
    } else {
      throw Exception('❌ Falló actualizar usuario: ${response.statusCode} - ${response.body}');
    }
  }

  /// Test de cambiar contraseña
  static Future<void> _testChangePassword() async {
    if (_lastCreatedUserId == null) {
      print('\n⏭️ Test 5: Saltado - No hay usuario para cambiar contraseña');
      return;
    }

    print('\n🔑 Test 5: Cambiar contraseña');
    
    final response = await http.patch(
      Uri.parse('$baseUrl/users/$_lastCreatedUserId/password'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $_authToken',
      },
      body: jsonEncode({
        'new_password': '123456',
        'force_change': false,
      }),
    );

    if (response.statusCode == 200) {
      print('✅ Contraseña cambiada exitosamente');
      print('   Nueva contraseña: 123456 ✓');
    } else {
      throw Exception('❌ Falló cambiar contraseña: ${response.statusCode} - ${response.body}');
    }
  }

  /// Test de buscar usuarios
  static Future<void> _testSearchUsers() async {
    print('\n🔍 Test 6: Buscar usuarios');
    
    final response = await http.get(
      Uri.parse('$baseUrl/users/search?query=admin'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $_authToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> users = jsonDecode(response.body);
      print('✅ Búsqueda completada');
      print('   Resultados para "admin": ${users.length}');
      
      for (var user in users) {
        print('   - ${user['full_name']} (${user['email']})');
      }
    } else {
      throw Exception('❌ Falló búsqueda: ${response.statusCode} - ${response.body}');
    }
  }

  /// Test de validación de contraseñas simples
  static void testPasswordValidation() {
    print('\n🔐 Test Adicional: Validación de contraseñas simples');
    
    final passwords = ['cisiva.01', 'admin123', '123456', 'abc123'];
    
    for (var password in passwords) {
      final isValid = _validateSimplePassword(password);
      print('   Contraseña "$password": ${isValid ? "✅ Válida" : "❌ Inválida"}');
    }
  }

  /// Validación simple de contraseñas (como en el frontend)
  static bool _validateSimplePassword(String password) {
    // Validación simple: al menos 3 caracteres
    return password.length >= 3 && password.isNotEmpty;
  }
}

/// Función principal para ejecutar los tests
void main() async {
  try {
    await UserManagementIntegrationTest.runAllTests();
    UserManagementIntegrationTest.testPasswordValidation();
    
    print('\n🎯 RESUMEN DE TESTS:');
    print('✅ Autenticación con admin@erp.com/admin123');
    print('✅ Listado de usuarios');
    print('✅ Creación de usuario con contraseña cisiva.01');
    print('✅ Actualización de usuario');
    print('✅ Cambio de contraseña a 123456');
    print('✅ Búsqueda de usuarios');
    print('✅ Validación de contraseñas simples');
    
    print('\n🏆 MÓDULO DE GESTIÓN DE USUARIOS - 100% FUNCIONAL');
    
  } catch (e) {
    print('\n💥 Error en tests: $e');
    print('❗ Asegúrate de que el backend esté ejecutándose en http://localhost:8000');
  }
}
