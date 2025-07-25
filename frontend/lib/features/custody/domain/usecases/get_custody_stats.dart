import '../repositories/custody_repository.dart';

class GetCustodyStats {
  final CustodyRepository repository;

  GetCustodyStats(this.repository);

  /// Obtiene estadísticas generales de resguardos
  /// Útil para dashboards y reportes
  Future<CustodyStats> call({
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    return repository.getCustodyStats(
      fromDate: fromDate,
      toDate: toDate,
    );
  }
}
