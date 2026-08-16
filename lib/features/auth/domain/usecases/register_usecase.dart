import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<Either<Failure, String>> call({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) {
    return _repository.register(
      fullName: fullName,
      phone: phone,
      password: password,
      email: email,
    );
  }
}
