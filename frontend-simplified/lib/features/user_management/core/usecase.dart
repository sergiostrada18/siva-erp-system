// 🏗️ Clean Architecture - User Management Module
// 📁 Core Layer - UseCase Base

import 'package:dartz/dartz.dart';
import 'failures.dart';

/// Base class para todos los casos de uso del módulo
abstract class UseCase<Type, Params> {
  Future<Either<UserManagementFailure, Type>> call(Params params);
}

/// Parámetros vacíos para casos de uso sin parámetros
class NoParams {
  const NoParams();
}
