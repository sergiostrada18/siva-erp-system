// 🛠️ Script de Prueba - Verificación de Autenticación
// Verifica que los datos de usuario se guarden y recuperen correctamente

import 'lib/utils/storage_util.dart';

void main() async {
  print('🔍 Verificando sistema de autenticación...');
  
  // Simular datos de usuario admin
  final userData = {
    'id': '687264a513286e031407643c',
    'email': 'admin@erp.com',
    'full_name': 'Administrador Sistema',
    'role': 'admin',
    'status': 'pending',
    'is_active': true,
    'permissions': [],
  };
  
  // Guardar datos usando StorageUtil
  print('💾 Guardando datos de usuario...');
  await StorageUtil.saveUserData(userData);
  await StorageUtil.saveToken('test-jwt-token');
  
  // Verificar recuperación
  print('📖 Recuperando datos...');
  final token = await StorageUtil.getToken();
  final role = await StorageUtil.getUserRole();
  final retrievedUserData = await StorageUtil.getUserData();
  final email = retrievedUserData?['email'];
  final name = retrievedUserData?['full_name'];
  final id = retrievedUserData?['id'];
  
  print('📊 Resultados:');
  print('Token: $token');
  print('Role: $role');
  print('Email: $email');
  print('Name: $name');
  print('ID: $id');
  print('User Data: $retrievedUserData');
  
  // Verificar si es admin
  final isAdmin = role == 'admin';
  print('🔐 Es administrador: $isAdmin');
  
  if (isAdmin) {
    print('✅ Autenticación correcta - Debería poder acceder a gestión de usuarios');
  } else {
    print('❌ Error en autenticación - No puede acceder a gestión de usuarios');
  }
}
