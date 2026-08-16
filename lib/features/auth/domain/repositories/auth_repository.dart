import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_token.dart';
import '../entities/user.dart';

/// Domain-level repository interface for authentication.
/// Implemented in the data layer — domain has no knowledge of the implementation.
abstract class AuthRepository {
  Future<Either<Failure, AuthToken>> loginWithPhone({
    required String phone,
    required String password,
  });

  Future<Either<Failure, AuthToken>> loginWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, String>> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  });

  Future<Either<Failure, AuthToken>> verifyOtp({
    required String verificationId,
    required String otp,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, User>> getCurrentUser();

  Future<Either<Failure, bool>> isAuthenticated();

  Future<Either<Failure, void>> forgotPassword({required String email});
}
