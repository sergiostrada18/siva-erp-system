// 🎯 IT Management Module - Base Use Case
// Clase base abstracta para todos los casos de uso

import 'package:dartz/dartz.dart';
import 'failure.dart';

abstract class UseCase<Type, Params> {
  Future<Either<ITFailure, Type>> call(Params params);
}

class NoParams {
  const NoParams();
}
