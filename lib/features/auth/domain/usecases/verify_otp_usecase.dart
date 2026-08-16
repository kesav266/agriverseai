import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_token.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase {
  final AuthRepository _repository;

  VerifyOtpUseCase(this._repository);

  Future<Either<Failure, AuthToken>> call({
    required String verificationId,
    required String otp,
  }) {
    return _repository.verifyOtp(
      verificationId: verificationId,
      otp: otp,
    );
  }
}
