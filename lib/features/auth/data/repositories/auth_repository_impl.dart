import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, AuthToken>> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
    try {
      final tokenModel = await _remoteDataSource.loginWithPhone(
        phone: phone,
        password: password,
      );
      await _localDataSource.saveTokens(
        accessToken: tokenModel.accessToken,
        refreshToken: tokenModel.refreshToken,
      );
      return Right(tokenModel.toEntity());
    } on UnauthorizedException {
      return const Left(
        AuthFailure(
          message: 'Invalid phone number or password',
          type: AuthFailureType.invalidCredentials,
        ),
      );
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, isTimeout: e.isTimeout));
    }
  }

  @override
  Future<Either<Failure, AuthToken>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
    try {
      final tokenModel = await _remoteDataSource.loginWithEmail(
        email: email,
        password: password,
      );
      await _localDataSource.saveTokens(
        accessToken: tokenModel.accessToken,
        refreshToken: tokenModel.refreshToken,
      );
      return Right(tokenModel.toEntity());
    } on UnauthorizedException {
      return const Left(
        AuthFailure(
          message: 'Invalid email or password',
          type: AuthFailureType.invalidCredentials,
        ),
      );
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, isTimeout: e.isTimeout));
    }
  }

  @override
  Future<Either<Failure, String>> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
    try {
      final verificationId = await _remoteDataSource.register(
        fullName: fullName,
        phone: phone,
        password: password,
        email: email,
      );
      return Right(verificationId);
    } on ServerException catch (e) {
      if (e.statusCode == 409) {
        return const Left(
          AuthFailure(
            message: 'An account with this phone number already exists',
            type: AuthFailureType.phoneAlreadyInUse,
          ),
        );
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, isTimeout: e.isTimeout));
    }
  }

  @override
  Future<Either<Failure, AuthToken>> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
    try {
      final tokenModel = await _remoteDataSource.verifyOtp(
        verificationId: verificationId,
        otp: otp,
      );
      await _localDataSource.saveTokens(
        accessToken: tokenModel.accessToken,
        refreshToken: tokenModel.refreshToken,
      );
      return Right(tokenModel.toEntity());
    } on ServerException catch (e) {
      if (e.statusCode == 400) {
        return const Left(
          AuthFailure(
            message: 'Invalid or expired OTP',
            type: AuthFailureType.invalidOtp,
          ),
        );
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, isTimeout: e.isTimeout));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.logout();
      }
    } catch (_) {
      // Best-effort server logout — always clear local state
    }
    await _localDataSource.clearTokens();
    await _localDataSource.clearCachedUser();
    return const Right(null);
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    if (await _networkInfo.isConnected) {
      try {
        final userModel = await _remoteDataSource.getCurrentUser();
        await _localDataSource.cacheUser(userModel);
        return Right(userModel.toEntity());
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      }
    }

    // Offline fallback to cached user
    final cached = await _localDataSource.getCachedUser();
    if (cached != null) {
      return Right(cached.toEntity());
    }
    return const Left(
      NetworkFailure(message: 'No internet connection and no cached data'),
    );
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    final token = await _localDataSource.getAccessToken();
    return Right(token != null);
  }

  @override
  Future<Either<Failure, void>> forgotPassword({required String email}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
    try {
      await _remoteDataSource.forgotPassword(email: email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    }
  }
}
