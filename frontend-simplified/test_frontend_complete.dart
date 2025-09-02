import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Script para probar automáticamente el frontend y detectar errores
class FrontendTester {
  final String baseUrl = 'http://localhost:8000';
  final String frontendUrl = 'http://localhost:3000';
  
  /// Ejecutar todas las pruebas
  Future<void> runAllTests() async {
    print('🚀 Iniciando test completo del ERP Frontend...');
    print('═══════════════════════════════════════════════════════════');
    
    // 1. Verificar que el backend esté corriendo
    await testBackendConnection();
    
    // 2. Probar endpoints de logística
    await testLogisticsEndpoints();
    
    // 3. Probar otros endpoints principales
    await testMainEndpoints();
    
    // 4. Verificar frontend (básico)
    await testFrontendAvailability();
    
    print('═══════════════════════════════════════════════════════════');
    print('✅ Test completo finalizado');
  }
  
  /// Verificar conexión con el backend
  Future<void> testBackendConnection() async {
    print('\n🔗 Probando conexión con backend...');
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/docs'),
        headers: {'accept': 'text/html'},
      ).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        print('  ✅ Backend corriendo en $baseUrl');
        print('  ✅ API Docs disponible en $baseUrl/docs');
      } else {
        print('  ❌ Backend responde con código: ${response.statusCode}');
      }
    } catch (e) {
      print('  ❌ Error de conexión con backend: $e');
      print('  💡 Asegúrate de que el backend esté corriendo:');
      print('     cd backend && python -m uvicorn app.main:app --reload');
    }
  }
  
  /// Probar endpoints de logística específicamente
  Future<void> testLogisticsEndpoints() async {
    print('\n🚛 Probando endpoints de Logística...');
    
    final logisticsEndpoints = [
      '/api/v1/logistics/assets/',
      '/api/v1/logistics/stats/',
      '/api/v1/logistics/alerts/',
      '/api/v1/logistics/maintenance/',
      '/api/v1/logistics/fuel/',
      '/api/v1/logistics/documents/',
    ];
    
    for (final endpoint in logisticsEndpoints) {
      await testEndpoint(endpoint);
    }
  }
  
  /// Probar otros endpoints principales
  Future<void> testMainEndpoints() async {
    print('\n📋 Probando otros endpoints principales...');
    
    final mainEndpoints = [
      '/api/v1/employees/',
      '/api/v1/assets/',
      '/api/v1/it/assets/',
      '/api/v1/procurement/suppliers/',
      '/api/v1/hr/employees/',
    ];
    
    for (final endpoint in mainEndpoints) {
      await testEndpoint(endpoint);
    }
  }
  
  /// Probar un endpoint específico
  Future<void> testEndpoint(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer dummy_token', // Para bypass básico
        },
      ).timeout(Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('  ✅ $endpoint - OK (${data is List ? data.length : 'object'} items)');
      } else if (response.statusCode == 401) {
        print('  🔐 $endpoint - Requiere autenticación (normal)');
      } else if (response.statusCode == 404) {
        print('  ⚠️  $endpoint - No encontrado');
      } else {
        print('  ❌ $endpoint - Error ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        print('  ⏱️  $endpoint - Timeout (puede requerir autenticación)');
      } else {
        print('  ❌ $endpoint - Error: ${e.toString().substring(0, 50)}...');
      }
    }
  }
  
  /// Verificar disponibilidad del frontend
  Future<void> testFrontendAvailability() async {
    print('\n🌐 Probando disponibilidad del frontend...');
    
    try {
      final response = await http.get(
        Uri.parse(frontendUrl),
        headers: {'accept': 'text/html'},
      ).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        print('  ✅ Frontend disponible en $frontendUrl');
        
        // Verificar que contiene elementos Flutter esperados
        final body = response.body.toLowerCase();
        if (body.contains('flutter') || body.contains('main.dart.js')) {
          print('  ✅ Aplicación Flutter detectada');
        } else {
          print('  ⚠️  No se detectó aplicación Flutter');
        }
      } else {
        print('  ❌ Frontend responde con código: ${response.statusCode}');
      }
    } catch (e) {
      print('  ❌ Error de conexión con frontend: $e');
      print('  💡 Asegúrate de que Flutter esté corriendo:');
      print('     cd frontend && flutter run -d chrome --web-port=3000');
    }
  }
  
  /// Probar datos específicos de logística
  Future<void> testLogisticsData() async {
    print('\n� Verificando datos de logística...');
    
    try {
      // Probar estadísticas
      final statsResponse = await http.get(
        Uri.parse('$baseUrl/api/v1/logistics/stats/'),
        headers: {'accept': 'application/json'},
      );
      
      if (statsResponse.statusCode == 200) {
        final stats = json.decode(statsResponse.body);
        print('  ✅ Estadísticas de logística disponibles:');
        print('     • Activos: ${stats['total_assets'] ?? 'N/A'}');
        print('     • Vehículos: ${stats['total_vehicles'] ?? 'N/A'}');
        print('     • En mantenimiento: ${stats['assets_in_maintenance'] ?? 'N/A'}');
      } else {
        print('  ❌ Error al obtener estadísticas: ${statsResponse.statusCode}');
      }
      
      // Probar activos
      final assetsResponse = await http.get(
        Uri.parse('$baseUrl/api/v1/logistics/assets/'),
        headers: {'accept': 'application/json'},
      );
      
      if (assetsResponse.statusCode == 200) {
        final assets = json.decode(assetsResponse.body);
        if (assets is List) {
          print('  ✅ ${assets.length} activos de logística encontrados');
          if (assets.isNotEmpty) {
            final firstAsset = assets.first;
            print('     • Ejemplo: ${firstAsset['name'] ?? 'N/A'} (${firstAsset['asset_code'] ?? 'N/A'})');
          }
        }
      } else {
        print('  ❌ Error al obtener activos: ${assetsResponse.statusCode}');
      }
      
    } catch (e) {
      print('  ❌ Error al verificar datos de logística: $e');
    }
  }
}

/// Función principal para ejecutar los tests
void main() async {
  final tester = FrontendTester();
  await tester.runAllTests();
  await tester.testLogisticsData();
  
  print('\n💡 CONSEJOS PARA DEBUGGING:');
  print('1. Si hay errores de conexión, verifica que ambos servidores estén corriendo');
  print('2. Para ver logs detallados del backend: cd backend && python -m uvicorn app.main:app --reload --log-level debug');
  print('3. Para ver logs del frontend: abre DevTools en Chrome (F12)');
  print('4. Para probar APIs manualmente: visita http://localhost:8000/docs');
  
  exit(0);
}
