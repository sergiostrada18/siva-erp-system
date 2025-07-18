// 📦 IT Management Module - IT Consumable Repository Interface
// Contrato del repositorio para gestión de consumibles

import 'package:dartz/dartz.dart';
import '../entities/it_consumable.dart';
import '../../core/failure.dart';

/// Contrato del repositorio de consumibles IT
abstract class ITConsumableRepository {
  /// Obtener todos los consumibles
  Future<Either<ITFailure, List<ITConsumable>>> getAllConsumables();

  /// Obtener consumible por ID
  Future<Either<ITFailure, ITConsumable?>> getConsumableById(String id);

  /// Obtener consumible por SKU
  Future<Either<ITFailure, ITConsumable?>> getConsumableBySKU(String sku);

  /// Obtener consumibles por tipo
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesByType(ConsumableType type);

  /// Obtener consumibles por estado
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesByStatus(ConsumableStatus status);

  /// Obtener consumibles por marca
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesByBrand(String brand);

  /// Obtener consumibles compatibles con un activo
  Future<Either<ITFailure, List<ITConsumable>>> getCompatibleConsumables(String assetId);

  /// Obtener consumibles en stock bajo
  Future<Either<ITFailure, List<ITConsumable>>> getLowStockConsumables();

  /// Obtener consumibles agotados
  Future<Either<ITFailure, List<ITConsumable>>> getOutOfStockConsumables();

  /// Obtener consumibles próximos a vencer
  Future<Either<ITFailure, List<ITConsumable>>> getExpiringSoonConsumables(int daysFromNow);

  /// Obtener consumibles vencidos
  Future<Either<ITFailure, List<ITConsumable>>> getExpiredConsumables();

  /// Crear nuevo consumible
  Future<Either<ITFailure, ITConsumable>> createConsumable(ITConsumable consumable);

  /// Actualizar consumible existente
  Future<Either<ITFailure, ITConsumable>> updateConsumable(String id, ITConsumable consumable);

  /// Eliminar consumible
  Future<Either<ITFailure, void>> deleteConsumable(String id);

  /// Actualizar stock
  Future<Either<ITFailure, ITConsumable>> updateStock(
    String consumableId,
    int newStock,
    String reason,
    String updatedBy,
  );

  /// Registrar movimiento de inventario
  Future<Either<ITFailure, ITConsumable>> recordMovement(
    String consumableId,
    ConsumableMovement movement,
  );

  /// Usar consumibles (reducir stock)
  Future<Either<ITFailure, ITConsumable>> useConsumables(
    String consumableId,
    int quantity,
    String usedBy,
    String? relatedAssetId,
    String? relatedTicketId,
    String? relatedMaintenanceId,
    String reason,
  );

  /// Devolver consumibles (aumentar stock)
  Future<Either<ITFailure, ITConsumable>> returnConsumables(
    String consumableId,
    int quantity,
    String returnedBy,
    String reason,
  );

  /// Reservar consumibles
  Future<Either<ITFailure, ITConsumable>> reserveConsumables(
    String consumableId,
    int quantity,
    String reservedBy,
    String reason,
  );

  /// Liberar reserva de consumibles
  Future<Either<ITFailure, ITConsumable>> unreserveConsumables(
    String consumableId,
    int quantity,
    String unreservedBy,
  );

  /// Transferir consumibles entre ubicaciones
  Future<Either<ITFailure, ITConsumable>> transferConsumables(
    String consumableId,
    int quantity,
    String fromLocation,
    String toLocation,
    String transferredBy,
  );

  /// Ajustar inventario
  Future<Either<ITFailure, ITConsumable>> adjustInventory(
    String consumableId,
    int newQuantity,
    String reason,
    String adjustedBy,
  );

  /// Buscar consumibles por texto
  Future<Either<ITFailure, List<ITConsumable>>> searchConsumables(String query);

  /// Obtener historial de movimientos
  Future<Either<ITFailure, List<ConsumableMovement>>> getMovementHistory(
    String consumableId,
    DateTime? startDate,
    DateTime? endDate,
  );

  /// Obtener estadísticas de consumibles
  Future<Either<ITFailure, Map<String, dynamic>>> getConsumableStatistics();

  /// Obtener valor total del inventario
  Future<Either<ITFailure, double>> getTotalInventoryValue();

  /// Obtener consumibles que necesitan reorden
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesNeedingReorder();

  /// Generar orden de compra sugerida
  Future<Either<ITFailure, Map<String, dynamic>>> generateSuggestedPurchaseOrder();

  /// Obtener métricas de uso por periodo
  Future<Either<ITFailure, Map<String, dynamic>>> getUsageMetrics(
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener consumibles por proveedor
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesBySupplier(String supplier);

  /// Obtener rotación de inventario
  Future<Either<ITFailure, Map<String, dynamic>>> getInventoryTurnover(
    DateTime startDate,
    DateTime endDate,
  );

  /// Exportar inventario a archivo
  Future<Either<ITFailure, String>> exportInventoryToFile(
    String format, // 'excel', 'csv', 'pdf'
  );

  /// Importar consumibles desde archivo
  Future<Either<ITFailure, List<ITConsumable>>> importConsumablesFromFile(
    String filePath,
    String importedBy,
  );

  /// Generar reporte de inventario
  Future<Either<ITFailure, String>> generateInventoryReport(
    String format, // 'pdf', 'excel'
    DateTime? startDate,
    DateTime? endDate,
  );

  /// Obtener alertas de inventario
  Future<Either<ITFailure, List<Map<String, dynamic>>>> getInventoryAlerts();

  /// Configurar niveles de stock mínimo/máximo
  Future<Either<ITFailure, ITConsumable>> configureStockLevels(
    String consumableId,
    int minimumStock,
    int maximumStock,
  );

  /// Obtener forecast de demanda
  Future<Either<ITFailure, Map<String, dynamic>>> getDemandForecast(
    String consumableId,
    int forecastDays,
  );

  /// Verificar disponibilidad de SKU
  Future<Either<ITFailure, bool>> isSKUAvailable(String sku);

  /// Obtener consumibles por ubicación
  Future<Either<ITFailure, List<ITConsumable>>> getConsumablesByLocation(String location);

  /// Generar código de barras para consumible
  Future<Either<ITFailure, String>> generateBarcode(String consumableId);

  /// Obtener movimientos por tipo
  Future<Either<ITFailure, List<ConsumableMovement>>> getMovementsByType(
    ConsumableMovementType type,
    DateTime startDate,
    DateTime endDate,
  );
}
