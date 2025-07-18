// 🏗️ Core - Base UseCase Interface
// Interfaz base para todos los casos de uso usando dartz Either

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// Interfaz base para todos los casos de uso
abstract class UseCase<Type, Params> {
  Future<Either<dynamic, Type>> call(Params params);
}

/// Clase para casos de uso que no requieren parámetros
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object> get props => [];
}
