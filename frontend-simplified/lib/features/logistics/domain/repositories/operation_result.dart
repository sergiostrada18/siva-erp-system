// Operation Result pattern for Clean Architecture following SOLID principles
// Single Responsibility: Handle success and failure cases for operations
// Open/Closed: Can be extended for different result types without modification

abstract class OperationResult<T> {
  const OperationResult();

  bool get isSuccess;
  bool get isFailure => !isSuccess;

  T? get data;
  String? get error;
  String? get message;

  // Factory methods following Open/Closed principle
  static OperationResult<T> success<T>(T data, {String? message}) =>
      _SuccessResult(data, message);

  static OperationResult<T> failure<T>(String error, {String? message}) =>
      _FailureResult(error, message);
}

class _SuccessResult<T> extends OperationResult<T> {
  final T _data;
  final String? _message;

  const _SuccessResult(this._data, this._message);

  @override
  bool get isSuccess => true;

  @override
  T get data => _data;

  @override
  String? get error => null;

  @override
  String? get message => _message;
}

class _FailureResult<T> extends OperationResult<T> {
  final String _error;
  final String? _message;

  const _FailureResult(this._error, this._message);

  @override
  bool get isSuccess => false;

  @override
  T? get data => null;

  @override
  String get error => _error;

  @override
  String? get message => _message;
}

// Alias for void operations
typedef VoidResult = OperationResult<void>;

extension VoidResultExtension on VoidResult {
  static VoidResult success({String? message}) =>
      OperationResult.success(null, message: message);

  static VoidResult failure(String error, {String? message}) =>
      OperationResult.failure(error, message: message);
}
