import '../entities/custody.dart';
import '../repositories/custody_repository.dart';

class CreateCustody {
  final CustodyRepository repository;

  CreateCustody(this.repository);

  Future<Custody> call(Custody custody) {
    return repository.createCustody(custody);
  }
}
