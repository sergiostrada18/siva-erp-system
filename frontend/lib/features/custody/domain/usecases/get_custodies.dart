import '../entities/custody.dart';
import '../repositories/custody_repository.dart';

class GetCustodies {
  final CustodyRepository repository;

  GetCustodies(this.repository);

  /// Obtiene resguardos con filtros opcionales
  Future<List<Custody>> call({
    CustodyStatus? status,
    CustodyType? type,
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    return repository.getCustodies(
      status: status,
      type: type,
      employeeId: employeeId,
      fromDate: fromDate,
      toDate: toDate,
    );
  }
}
