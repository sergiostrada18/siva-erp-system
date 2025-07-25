import '../entities/custody.dart';

/// Repository interface para el módulo de resguardos
/// Siguiendo principios de Clean Architecture
abstract class CustodyRepository {
  /// Obtiene todos los resguardos con filtros opcionales
  Future<List<Custody>> getCustodies({
    CustodyStatus? status,
    CustodyType? type,
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  });

  /// Obtiene un resguardo específico por ID
  Future<Custody?> getCustodyById(String id);

  /// Crea un nuevo resguardo
  /// Retorna el resguardo creado con el ID asignado
  Future<Custody> createCustody(Custody custody);

  /// Actualiza un resguardo existente
  Future<Custody> updateCustody(Custody custody);

  /// Elimina un resguardo (soft delete)
  Future<void> deleteCustody(String id);

  /// Devuelve un resguardo completo o parcial
  Future<Custody> returnCustody(
    String id, {
    required String returnNotes,
    String? returnCondition,
    bool isPartialReturn = false,
    List<String>? returnedAssetCodes,
  });

  /// Obtiene resguardos por empleado
  Future<List<Custody>> getCustodiesByEmployee(String employeeId);

  /// Obtiene resguardos que contienen un activo específico
  Future<List<Custody>> getCustodiesByAsset(String assetCode);

  /// Obtiene resguardos activos de un empleado
  Future<List<Custody>> getActiveCustodiesByEmployee(String employeeId);

  /// Verifica si un activo está actualmente en resguardo
  Future<bool> isAssetInCustody(String assetCode);

  /// Obtiene estadísticas de resguardos
  Future<CustodyStats> getCustodyStats({
    DateTime? fromDate,
    DateTime? toDate,
  });
}

/// Estadísticas de resguardos
class CustodyStats {
  final int totalCustodies;
  final int activeCustodies;
  final int returnedCustodies;
  final int overdueCustodies;
  final int assetsInCustody;

  const CustodyStats({
    required this.totalCustodies,
    required this.activeCustodies,
    required this.returnedCustodies,
    required this.overdueCustodies,
    required this.assetsInCustody,
  });
}
