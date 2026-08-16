import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<TokenModel> loginWithPhone({
    required String phone,
    required String password,
  });

  Future<TokenModel> loginWithEmail({
    required String email,
    required String password,
  });

  Future<String> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  });

  Future<TokenModel> verifyOtp({
    required String verificationId,
    required String otp,
  });

  Future<void> logout();

  Future<UserModel> getCurrentUser();

  Future<void> forgotPassword({required String email});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _client;

  AuthRemoteDataSourceImpl({required Dio client}) : _client = client;

  @override
  Future<TokenModel> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.login,
        data: {'phone': phone, 'password': password},
      );
      return TokenModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<TokenModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      return TokenModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<String> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.register,
        data: {
          'full_name': fullName,
          'phone': phone,
          'password': password,
          if (email != null) 'email': email,
        },
      );
      return response.data['data']['verification_id'] as String;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<TokenModel> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final response = await _client.post(
        ApiEndpoints.verifyOtp,
        data: {
          'verification_id': verificationId,
          'otp': otp,
        },
      );
      return TokenModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.post(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _client.get(ApiEndpoints.currentUser);
      return UserModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _client.post(
        ApiEndpoints.forgotPassword,
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.error is Exception) return e.error as Exception;
    return ServerException(
      message: 'An unexpected error occurred',
      statusCode: e.response?.statusCode,
    );
  }
}
