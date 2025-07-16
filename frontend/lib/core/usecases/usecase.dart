/// 🏗️ CLEAN ARCHITECTURE - Core Layer  
/// 📋 Caso de uso base siguiendo principios SOLID
/// 
/// Esta clase abstracta define el contrato para todos los casos de uso,
/// asegurando que sigan un patrón consistente y sean fáciles de testear.

import '../error/result_either.dart';

/// Clase base abstracta para todos los casos de uso
/// 
/// Siguiendo el principio de responsabilidad única (SRP):
/// - Cada caso de uso tiene una sola responsabilidad
/// - Encapsula la lógica de negocio específica
/// - Es independiente de la UI y de las fuentes de datos
/// 
/// Parámetros:
/// - [Params]: Tipo de parámetros de entrada
/// - [ReturnType]: Tipo de dato que retorna en caso de éxito
abstract class UseCase<ReturnType, Params> {
  /// Ejecuta el caso de uso
  /// 
  /// Este método debe ser implementado por cada caso de uso concreto
  /// y contener toda la lógica de negocio necesaria.
  /// 
  /// Retorna Either<Failure, ReturnType> para manejo explícito de errores
  Future<ResultEither<ReturnType>> call(Params params);
}

/// Caso de uso sin parámetros
/// 
/// Para casos de uso que no requieren parámetros de entrada,
/// usar NoParams como tipo de parámetro.
abstract class UseCaseNoParams<ReturnType> {
  /// Ejecuta el caso de uso sin parámetros
  Future<ResultEither<ReturnType>> call();
}

/// Clase para representar ausencia de parámetros
class NoParams {
  const NoParams();
}

/// Parámetros base para casos de uso de paginación
class PaginationParams {
  final int page;
  final int limit;
  final String? search;
  final Map<String, dynamic>? filters;

  const PaginationParams({
    this.page = 1,
    this.limit = 20,
    this.search,
    this.filters,
  });

  /// Crea una copia con nuevos valores
  PaginationParams copyWith({
    int? page,
    int? limit,
    String? search,
    Map<String, dynamic>? filters,
  }) {
    return PaginationParams(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      search: search ?? this.search,
      filters: filters ?? this.filters,
    );
  }
}

/// Resultado de paginación genérico
class PaginatedResult<T> {
  final List<T> items;
  final int totalItems;
  final int totalPages;
  final int currentPage;
  final bool hasNext;
  final bool hasPrevious;

  const PaginatedResult({
    required this.items,
    required this.totalItems,
    required this.totalPages,
    required this.currentPage,
    required this.hasNext,
    required this.hasPrevious,
  });

  /// Crea un resultado vacío
  factory PaginatedResult.empty() {
    return const PaginatedResult(
      items: [],
      totalItems: 0,
      totalPages: 0,
      currentPage: 1,
      hasNext: false,
      hasPrevious: false,
    );
  }
}
