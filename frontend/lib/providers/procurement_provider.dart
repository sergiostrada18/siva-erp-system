import 'package:flutter/foundation.dart';
import '../models/procurement.dart';
import '../services/api_service.dart';

class ProcurementProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<PurchaseOrder> _purchaseOrders = [];
  List<Supplier> _suppliers = [];
  List<PurchaseRequest> _purchaseRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PurchaseOrder> get purchaseOrders => _purchaseOrders;
  List<Supplier> get suppliers => _suppliers;
  List<PurchaseRequest> get purchaseRequests => _purchaseRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Órdenes de compra
  Future<void> fetchPurchaseOrders() async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.get('/api/v1/procurement/orders');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _purchaseOrders = data.map((json) => PurchaseOrder.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Error al cargar órdenes de compra: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      _loadMockPurchaseOrders();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createPurchaseOrder(PurchaseOrder order) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/api/v1/procurement/orders',
        data: order.toJson(),
      );
      
      if (response.statusCode == 201) {
        await fetchPurchaseOrders();
        return true;
      } else {
        _errorMessage = 'Error al crear orden de compra: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePurchaseOrder(PurchaseOrder order) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/procurement/orders/${order.id}',
        data: order.toJson(),
      );
      
      if (response.statusCode == 200) {
        await fetchPurchaseOrders();
        return true;
      } else {
        _errorMessage = 'Error al actualizar orden de compra: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> approvePurchaseOrder(String orderId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/procurement/orders/$orderId/approve',
      );
      
      if (response.statusCode == 200) {
        await fetchPurchaseOrders();
        return true;
      } else {
        _errorMessage = 'Error al aprobar orden de compra: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Proveedores
  Future<void> fetchSuppliers() async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.get('/api/v1/procurement/suppliers');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _suppliers = data.map((json) => Supplier.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Error al cargar proveedores: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      _loadMockSuppliers();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createSupplier(Supplier supplier) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/api/v1/procurement/suppliers',
        data: supplier.toJson(),
      );
      
      if (response.statusCode == 201) {
        await fetchSuppliers();
        return true;
      } else {
        _errorMessage = 'Error al crear proveedor: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateSupplier(Supplier supplier) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/procurement/suppliers/${supplier.id}',
        data: supplier.toJson(),
      );
      
      if (response.statusCode == 200) {
        await fetchSuppliers();
        return true;
      } else {
        _errorMessage = 'Error al actualizar proveedor: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> toggleSupplierStatus(int supplierId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/procurement/suppliers/$supplierId/toggle-status',
      );
      
      if (response.statusCode == 200) {
        await fetchSuppliers();
        return true;
      } else {
        _errorMessage = 'Error al cambiar estado del proveedor: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Solicitudes de compra
  Future<void> fetchPurchaseRequests() async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.get('/api/v1/procurement/requests');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _purchaseRequests = data.map((json) => PurchaseRequest.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Error al cargar solicitudes de compra: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      _loadMockPurchaseRequests();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createPurchaseRequest(PurchaseRequest request) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/api/v1/procurement/requests',
        data: request.toJson(),
      );
      
      if (response.statusCode == 201) {
        await fetchPurchaseRequests();
        return true;
      } else {
        _errorMessage = 'Error al crear solicitud de compra: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> approvePurchaseRequest(String requestId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/procurement/requests/$requestId/approve',
      );
      
      if (response.statusCode == 200) {
        await fetchPurchaseRequests();
        return true;
      } else {
        _errorMessage = 'Error al aprobar solicitud: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> convertRequestToOrder(String requestId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/api/v1/procurement/requests/$requestId/convert-to-order',
      );
      
      if (response.statusCode == 200) {
        await fetchPurchaseRequests();
        await fetchPurchaseOrders();
        return true;
      } else {
        _errorMessage = 'Error al convertir solicitud a orden: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Estadísticas
  Future<Map<String, dynamic>> getProcurementStats() async {
    try {
      final response = await _apiService.dio.get('/api/v1/procurement/stats');
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      _errorMessage = 'Error al obtener estadísticas: $e';
    }
    
    // Estadísticas simuladas
    return {
      'totalOrders': _purchaseOrders.length,
      'pendingOrders': _purchaseOrders.where((o) => o.status == PurchaseOrderStatus.pending).length,
      'approvedOrders': _purchaseOrders.where((o) => o.status == PurchaseOrderStatus.approved).length,
      'deliveredOrders': _purchaseOrders.where((o) => o.status == PurchaseOrderStatus.delivered).length,
      'totalAmount': _purchaseOrders.fold<double>(0, (sum, order) => sum + order.total),
      'activeSuppliers': _suppliers.where((s) => s.isActive).length,
      'pendingRequests': _purchaseRequests.where((r) => r.status == PurchaseRequestStatus.pending).length,
      'approvedRequests': _purchaseRequests.where((r) => r.status == PurchaseRequestStatus.approved).length,
    };
  }

  // Cargar datos iniciales
  Future<void> loadAllData() async {
    await Future.wait([
      fetchPurchaseOrders(),
      fetchSuppliers(),
      fetchPurchaseRequests(),
    ]);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _loadMockPurchaseOrders() {
    _purchaseOrders = [
      PurchaseOrder(
        id: 'PO-2024-001',
        supplierId: 1,
        supplierName: 'Tech Solutions Inc.',
        date: DateTime.now().subtract(const Duration(days: 1)),
        total: 15750.0,
        status: PurchaseOrderStatus.pending,
        itemCount: 5,
        department: 'IT',
        requestedBy: 'Ana Martínez',
        items: [],
      ),
      PurchaseOrder(
        id: 'PO-2024-002',
        supplierId: 2,
        supplierName: 'Office Supplies Co.',
        date: DateTime.now().subtract(const Duration(days: 2)),
        total: 2340.0,
        status: PurchaseOrderStatus.approved,
        itemCount: 12,
        department: 'Administración',
        requestedBy: 'Carlos López',
        items: [],
      ),
    ];
  }

  void _loadMockSuppliers() {
    _suppliers = [
      Supplier(
        id: 1,
        name: 'Tech Solutions Inc.',
        contactPerson: 'Juan Carlos García',
        email: 'ventas@techsolutions.com',
        phone: '+1-555-0123',
        rating: 4.8,
        category: 'Tecnología',
        isActive: true,
        address: '123 Tech St, Silicon Valley',
      ),
      Supplier(
        id: 2,
        name: 'Office Supplies Co.',
        contactPerson: 'María Rodríguez',
        email: 'contacto@officesupplies.com',
        phone: '+1-555-0124',
        rating: 4.2,
        category: 'Oficina',
        isActive: true,
        address: '456 Office Ave, Business District',
      ),
    ];
  }

  void _loadMockPurchaseRequests() {
    _purchaseRequests = [
      PurchaseRequest(
        id: 'PR-2024-001',
        requestedBy: 'Ana Martínez',
        department: 'IT',
        date: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Laptops para nuevos empleados',
        priority: PurchaseRequestPriority.high,
        status: PurchaseRequestStatus.pending,
        estimatedCost: 12000.0,
        justification: 'Necesarios para nuevos empleados que ingresan la próxima semana',
      ),
      PurchaseRequest(
        id: 'PR-2024-002',
        requestedBy: 'Carlos López',
        department: 'HR',
        date: DateTime.now().subtract(const Duration(days: 2)),
        description: 'Material de oficina para Q1',
        priority: PurchaseRequestPriority.medium,
        status: PurchaseRequestStatus.approved,
        estimatedCost: 800.0,
        justification: 'Reposición de material de oficina para el primer trimestre',
      ),
    ];
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
