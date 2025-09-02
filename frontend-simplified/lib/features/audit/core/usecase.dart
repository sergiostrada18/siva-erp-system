// 🏗️ Clean Architecture - Audit Module
// 📁 Core Layer - Use Case Base

import 'package:dartz/dartz.dart';
import 'failures.dart';

/// Clase base para casos de uso
abstract class UseCase<Type, Params> {
  Future<Either<AuditFailure, Type>> call(Params params);
}

/// Clase para casos de uso sin parámetros
class NoParams {
  const NoParams();
}
