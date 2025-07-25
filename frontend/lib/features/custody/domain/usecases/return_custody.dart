import '../entities/custody.dart';
import '../repositories/custody_repository.dart';

class ReturnCustody {
  final CustodyRepository repository;

  ReturnCustody(this.repository);

  /// Devuelve un resguardo completo o parcial
  Future<Custody> call(
    String id, {
    required String returnNotes,
    String? returnCondition,
    bool isPartialReturn = false,
    List<String>? returnedAssetCodes,
  }) {
    return repository.returnCustody(
      id,
      returnNotes: returnNotes,
      returnCondition: returnCondition,
      isPartialReturn: isPartialReturn,
      returnedAssetCodes: returnedAssetCodes,
    );
  }
}
