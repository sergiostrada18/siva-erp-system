import '../repositories/custody_repository.dart';

class CheckAssetInCustody {
  final CustodyRepository repository;

  CheckAssetInCustody(this.repository);

  /// Verifica si un activo está actualmente en resguardo
  /// Útil para validaciones antes de asignar o transferir activos
  Future<bool> call(String assetCode) {
    return repository.isAssetInCustody(assetCode);
  }
}
