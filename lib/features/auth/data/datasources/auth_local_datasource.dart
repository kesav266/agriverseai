import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/services/secure_storage.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> clearTokens();

  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCachedUser();

  Future<void> setOnboardingComplete(bool complete);
  Future<bool> isOnboardingComplete();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage _storage;

  static const _cachedUserKey = 'cached_user';

  AuthLocalDataSourceImpl({required FlutterSecureStorage storage})
      : _storage = storage;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(
      key: SecureStorageKeys.accessToken,
      value: accessToken,
    );
    await _storage.write(
      key: SecureStorageKeys.refreshToken,
      value: refreshToken,
    );
  }

  @override
  Future<String?> getAccessToken() {
    return _storage.read(key: SecureStorageKeys.accessToken);
  }

  @override
  Future<String?> getRefreshToken() {
    return _storage.read(key: SecureStorageKeys.refreshToken);
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: SecureStorageKeys.accessToken);
    await _storage.delete(key: SecureStorageKeys.refreshToken);
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    await _storage.write(
      key: _cachedUserKey,
      value: jsonEncode(user.toJson()),
    );
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final jsonStr = await _storage.read(key: _cachedUserKey);
    if (jsonStr == null) return null;
    return UserModel.fromJson(
      jsonDecode(jsonStr) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> clearCachedUser() async {
    await _storage.delete(key: _cachedUserKey);
  }

  @override
  Future<void> setOnboardingComplete(bool complete) async {
    await _storage.write(
      key: SecureStorageKeys.onboardingComplete,
      value: complete.toString(),
    );
  }

  @override
  Future<bool> isOnboardingComplete() async {
    final value = await _storage.read(
      key: SecureStorageKeys.onboardingComplete,
    );
    return value == 'true';
  }
}
