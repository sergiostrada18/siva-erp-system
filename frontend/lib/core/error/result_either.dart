/// 🏗️ CLEAN ARCHITECTURE - Core Layer
/// 📋 Tipo para manejo de resultados Either<Failure, Success>
/// 
/// Este archivo define el tipo Either para manejo funcional de errores,
/// siguiendo el patrón Railway-Oriented Programming para evitar excepciones.

import 'failures.dart';

/// Clase base abstracta para Either
/// 
/// En lugar de lanzar excepciones, todos los casos de uso devuelven
/// Either<Failure, T> donde:
/// - Left(Failure): Indica un error
/// - Right(T): Indica éxito con datos de tipo T
/// 
/// Esto permite:
/// - Manejo explícito de errores
/// - Código más predecible y testeable
/// - Evita crashes por excepciones no capturadas
abstract class Either<L, R> {
  const Either();
  
  /// Ejecuta una función dependiendo del tipo de resultado
  T fold<T>(T Function(L) ifLeft, T Function(R) ifRight);
  
  /// Verifica si es un Left (error)
  bool isLeft();
  
  /// Verifica si es un Right (éxito)
  bool isRight();
  
  /// Mapea el valor de Right si existe
  Either<L, T> map<T>(T Function(R) mapper);
  
  /// Mapea el valor de Left si existe
  Either<T, R> leftMap<T>(T Function(L) mapper);
}

/// Implementación de Left (error)
class Left<L, R> extends Either<L, R> {
  final L value;
  
  const Left(this.value);
  
  @override
  T fold<T>(T Function(L) ifLeft, T Function(R) ifRight) => ifLeft(value);
  
  @override
  bool isLeft() => true;
  
  @override
  bool isRight() => false;
  
  @override
  Either<L, T> map<T>(T Function(R) mapper) => Left<L, T>(value);
  
  @override
  Either<T, R> leftMap<T>(T Function(L) mapper) => Left<T, R>(mapper(value));
}

/// Implementación de Right (éxito)
class Right<L, R> extends Either<L, R> {
  final R value;
  
  const Right(this.value);
  
  @override
  T fold<T>(T Function(L) ifLeft, T Function(R) ifRight) => ifRight(value);
  
  @override
  bool isLeft() => false;
  
  @override
  bool isRight() => true;
  
  @override
  Either<L, T> map<T>(T Function(R) mapper) => Right<L, T>(mapper(value));
  
  @override
  Either<T, R> leftMap<T>(T Function(L) mapper) => Right<T, R>(value);
}

/// Alias de tipo para resultados que pueden fallar
typedef ResultEither<T> = Either<Failure, T>;

/// Extensiones para facilitar el trabajo con Either
extension EitherExtensions<T> on Either<Failure, T> {
  /// Obtiene el valor o null si es un error
  T? get valueOrNull => fold((failure) => null, (value) => value);
  
  /// Obtiene el error o null si es exitoso
  Failure? get failureOrNull => fold((failure) => failure, (value) => null);
  
  /// Verifica si el resultado es exitoso
  bool get isSuccess => isRight();
  
  /// Verifica si el resultado es un error
  bool get isFailure => isLeft();
  
  /// Ejecuta una función solo si el resultado es exitoso
  Either<Failure, R> mapSuccess<R>(R Function(T) mapper) {
    return map(mapper);
  }
  
  /// Ejecuta una función solo si el resultado es un error
  Either<Failure, T> mapFailure(Failure Function(Failure) mapper) {
    return leftMap(mapper);
  }
}

/// Clase para crear resultados exitosos de manera consistente
class Success {
  /// Crea un resultado exitoso
  static Either<Failure, T> right<T>(T value) => Right(value);
  
  /// Crea un resultado de error
  static Either<Failure, T> left<T>(Failure failure) => Left(failure);
  
  /// Crea un resultado exitoso sin datos
  static Either<Failure, void> unit() => const Right(null);
}
