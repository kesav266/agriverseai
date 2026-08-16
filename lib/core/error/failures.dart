import 'package:equatable/equatable.dart';

/// Base failure class — all domain-level errors extend this.
/// Failures are returned via Either<Failure, T> from repositories.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  final int? statusCode;
  final String? endpoint;

  const ServerFailure({
    required super.message,
    super.code,
    this.statusCode,
    this.endpoint,
  });

  @override
  List<Object?> get props => [message, code, statusCode, endpoint];
}

class NetworkFailure extends Failure {
  final bool isTimeout;

  const NetworkFailure({
    required super.message,
    super.code,
    this.isTimeout = false,
  });

  @override
  List<Object?> get props => [message, code, isTimeout];
}

class CacheFailure extends Failure {
  final String? key;

  const CacheFailure({
    required super.message,
    super.code,
    this.key,
  });

  @override
  List<Object?> get props => [message, code, key];
}

class AuthFailure extends Failure {
  final AuthFailureType type;

  const AuthFailure({
    required super.message,
    required this.type,
    super.code,
  });

  @override
  List<Object?> get props => [message, code, type];
}

enum AuthFailureType {
  invalidCredentials,
  tokenExpired,
  accountDisabled,
  accountNotFound,
  emailAlreadyInUse,
  phoneAlreadyInUse,
  invalidOtp,
  otpExpired,
  unauthorized,
}

class ValidationFailure extends Failure {
  final Map<String, String> fieldErrors;

  const ValidationFailure({
    required super.message,
    required this.fieldErrors,
    super.code,
  });

  @override
  List<Object?> get props => [message, code, fieldErrors];
}
