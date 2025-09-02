/// Estados del BLoC de resguardos
library;

import 'package:equatable/equatable.dart';
import '../../domain/entities/custody.dart';

abstract class CustodyState extends Equatable {
  const CustodyState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class CustodyInitial extends CustodyState {}

/// Estado de carga
class CustodyLoading extends CustodyState {}

/// Estado con datos cargados
class CustodyLoaded extends CustodyState {
  final List<Custody> custodies;
  final List<Custody> filteredCustodies;
  final String? searchQuery;
  final CustodyStatus? statusFilter;
  final String? employeeFilter;

  const CustodyLoaded({
    required this.custodies,
    required this.filteredCustodies,
    this.searchQuery,
    this.statusFilter,
    this.employeeFilter,
  });

  @override
  List<Object?> get props => [
        custodies,
        filteredCustodies,
        searchQuery,
        statusFilter,
        employeeFilter,
      ];

  CustodyLoaded copyWith({
    List<Custody>? custodies,
    List<Custody>? filteredCustodies,
    String? searchQuery,
    CustodyStatus? statusFilter,
    String? employeeFilter,
  }) {
    return CustodyLoaded(
      custodies: custodies ?? this.custodies,
      filteredCustodies: filteredCustodies ?? this.filteredCustodies,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      employeeFilter: employeeFilter ?? this.employeeFilter,
    );
  }
}

/// Estado de error
class CustodyError extends CustodyState {
  final String message;
  final String? details;

  const CustodyError({
    required this.message,
    this.details,
  });

  @override
  List<Object?> get props => [message, details];
}

/// Estado de operación exitosa
class CustodyOperationSuccess extends CustodyState {
  final String message;
  final Custody? custody;
  final String? operationType;

  const CustodyOperationSuccess({
    required this.message,
    this.custody,
    this.operationType,
  });

  @override
  List<Object?> get props => [message, custody, operationType];
}
