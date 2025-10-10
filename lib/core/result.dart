/// Represents the result of an operation that can either succeed with a value or fail with an error
class Result<T> {
  final T? _value;
  final AppError? _error;
  
  const Result._({T? value, AppError? error})
      : _value = value,
        _error = error;
  
  /// Creates a success result with the given value
  factory Result.success(T value) => Result._(value: value);
  
  /// Creates an error result with the given error
  factory Result.failure(AppError error) => Result._(error: error);
  
  /// Returns true if this result represents a success
  bool get isSuccess => _error == null;
  
  /// Returns true if this result represents a failure
  bool get isFailure => _error != null;
  
  /// Gets the value of this result
  /// Throws an exception if this result is a failure
  T get value {
    if (isFailure) {
      throw Exception('Cannot get value of a failure result');
    }
    return _value as T;
  }
  
  /// Gets the error of this result
  /// Throws an exception if this result is a success
  AppError get error {
    if (isSuccess) {
      throw Exception('Cannot get error of a success result');
    }
    return _error!;
  }
  
  /// Maps a success result to a new value using the provided function
  Result<R> map<R>(R Function(T) mapper) {
    if (isSuccess) {
      return Result.success(mapper(value));
    } else {
      return Result.failure(error);
    }
  }
  
  /// Handles both success and failure cases
  R fold<R>(R Function(T) onSuccess, R Function(AppError) onFailure) {
    if (isSuccess) {
      return onSuccess(value);
    } else {
      return onFailure(error);
    }
  }
}

/// Represents an error that can occur in the application
class AppError {
  /// The type of error
  final ErrorType type;
  
  /// The error message
  final String message;
  
  /// The error code, if any
  final String? code;
  
  /// The original exception or error that caused this error, if any
  final dynamic originalError;
  
  /// Creates a new application error
  const AppError({
    required this.type,
    required this.message,
    this.code,
    this.originalError,
  });
  
  /// Creates a new network error
  factory AppError.network(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.network,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  /// Creates a new server error
  factory AppError.server(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.server,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  /// Creates a new cache error
  factory AppError.cache(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.cache,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  /// Creates a new validation error
  factory AppError.validation(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.validation,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  /// Creates a new authentication error
  factory AppError.auth(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.auth,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  /// Creates a new unknown error
  factory AppError.unknown(String message, {String? code, dynamic originalError}) => AppError(
    type: ErrorType.unknown,
    message: message,
    code: code,
    originalError: originalError,
  );
  
  @override
  String toString() => 'AppError{type: $type, message: $message, code: $code}';
}

/// The type of error that can occur in the application
enum ErrorType {
  /// Network-related errors
  network,
  
  /// Server-related errors
  server,
  
  /// Cache-related errors
  cache,
  
  /// Validation errors
  validation,
  
  /// Authentication errors
  auth,
  
  /// Unknown errors
  unknown,
}