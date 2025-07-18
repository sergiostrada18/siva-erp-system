/// 🏗️ CLEAN ARCHITECTURE - Core Layer
/// 📋 Base para manejo de errores siguiendo principios SOLID
/// 
/// Esta clase base define el contrato para todos los fallos en la aplicación,
/// permitiendo un manejo consistente de errores a través de todas las capas.

import 'package:equatable/equatable.dart';

/// Clase abstracta base para todos los fallos en la aplicación
/// 
/// Siguiendo el principio de Clean Architecture, esta clase:
/// - Define un contrato común para todos los errores
/// - Permite manejo polimórfico de errores
/// - Facilita testing y debugging
/// - Separa la lógica de error de la implementación
abstract class Failure extends Equatable {
  /// Mensaje de error legible para el usuario
  final String message;
  
  /// Código de error específico para debugging
  final String? code;
  
  /// Detalles adicionales del error (para logging)
  final Map<String, dynamic>? details;

  const Failure({
    required this.message,
    this.code,
    this.details,
  });

  @override
  List<Object?> get props => [message, code, details];
}

/// Fallo de servidor - problemas de conectividad o respuesta del backend
class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
    super.details,
  });

  /// Factory para crear fallo de servidor con código de estado HTTP
  factory ServerFailure.fromHttpCode(int statusCode, [String? message]) {
    switch (statusCode) {
      case 400:
        return const ServerFailure(
          message: 'Solicitud inválida',
          code: 'BAD_REQUEST',
        );
      case 401:
        return const ServerFailure(
          message: 'No autorizado. Por favor inicie sesión nuevamente',
          code: 'UNAUTHORIZED',
        );
      case 403:
        return const ServerFailure(
          message: 'No tiene permisos para realizar esta acción',
          code: 'FORBIDDEN',
        );
      case 404:
        return const ServerFailure(
          message: 'Recurso no encontrado',
          code: 'NOT_FOUND',
        );
      case 500:
        return const ServerFailure(
          message: 'Error interno del servidor',
          code: 'INTERNAL_SERVER_ERROR',
        );
      default:
        return ServerFailure(
          message: message ?? 'Error del servidor',
          code: 'SERVER_ERROR_$statusCode',
        );
    }
  }
}

/// Fallo de caché - problemas con almacenamiento local
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
    super.details,
  });
}

/// Fallo de red - problemas de conectividad
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    super.details,
  });
}

/// Fallo de validación - datos inválidos
class ValidationFailure extends Failure {
  /// Campo específico que falló la validación
  final String? field;

  const ValidationFailure({
    required super.message,
    this.field,
    super.code,
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, field];
}

/// Fallo de mapeo - problemas al convertir datos entre capas
class MappingFailure extends Failure {
  /// Tipo de dato que falló al mapear
  final String dataType;
  
  /// Datos originales que causaron el fallo
  final dynamic originalData;

  const MappingFailure({
    required super.message,
    required this.dataType,
    this.originalData,
    super.code,
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, dataType, originalData];

  /// Factory para crear fallo de mapeo con información específica
  factory MappingFailure.fromException({
    required String dataType,
    required Exception exception,
    dynamic originalData,
  }) {
    return MappingFailure(
      message: 'Error al procesar datos de $dataType: ${exception.toString()}',
      dataType: dataType,
      originalData: originalData,
      code: 'MAPPING_ERROR',
      details: {
        'exception': exception.toString(),
        'dataType': dataType,
        'originalData': originalData?.toString(),
      },
    );
  }
}

/// Fallo de autorización - problemas de permisos específicos
class AuthorizationFailure extends Failure {
  /// Acción que se intentó realizar
  final String action;
  
  /// Recurso al que se intentó acceder
  final String? resource;

  const AuthorizationFailure({
    required super.message,
    required this.action,
    this.resource,
    super.code,
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, action, resource];
}

/// Fallo de negocio - violación de reglas de negocio
class BusinessFailure extends Failure {
  /// Regla de negocio específica que se violó
  final String businessRule;

  const BusinessFailure({
    required super.message,
    required this.businessRule,
    super.code,
    super.details,
  });

  @override
  List<Object?> get props => [message, code, details, businessRule];
}
