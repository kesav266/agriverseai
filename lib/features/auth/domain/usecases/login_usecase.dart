import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_token.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<Either<Failure, AuthToken>> callWithPhone({
    required String phone,
    required String password,
  }) {
    return _repository.loginWithPhone(phone: phone, password: password);
  }

  Future<Either<Failure, AuthToken>> callWithEmail({
    required String email,
    required String password,
  }) {
    return _repository.loginWithEmail(email: email, password: password);
  }
}
