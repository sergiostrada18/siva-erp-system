import '../entities/custody.dart';
import '../repositories/custody_repository.dart';

class GetActiveCustodiesByEmployee {
  final CustodyRepository repository;

  GetActiveCustodiesByEmployee(this.repository);

  /// Obtiene los resguardos activos de un empleado específico
  Future<List<Custody>> call(String employeeId) {
    return repository.getActiveCustodiesByEmployee(employeeId);
  }
}
