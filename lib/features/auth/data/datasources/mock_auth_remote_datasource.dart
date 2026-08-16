import '../../../../core/error/exceptions.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  final List<UserModel> _users = <UserModel>[];
  UserModel? _currentUser;

  @override
  Future<TokenModel> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    if (phone.isEmpty || password.isEmpty) {
      throw UnauthorizedException(message: 'Phone and password are required');
    }

    _currentUser = _buildUser(
      phone: phone,
      email: null,
      fullName: 'Demo Farmer',
    );
    _users.add(_currentUser!);

    return const TokenModel(
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      expiresIn: 3600,
    );
  }

  @override
  Future<TokenModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw UnauthorizedException(message: 'Email and password are required');
    }

    _currentUser = _buildUser(
      phone: '0000000000',
      email: email,
      fullName: 'Demo Farmer',
    );
    _users.add(_currentUser!);

    return const TokenModel(
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      expiresIn: 3600,
    );
  }

  @override
  Future<String> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) async {
    if (fullName.isEmpty || phone.isEmpty || password.isEmpty) {
      throw ServerException(message: 'Please fill in all fields', statusCode: 400);
    }

    _currentUser = _buildUser(
      phone: phone,
      email: email,
      fullName: fullName,
    );
    _users.add(_currentUser!);

    return 'mock-verification-id';
  }

  @override
  Future<TokenModel> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    if (verificationId.isEmpty || otp.isEmpty) {
      throw ServerException(message: 'Invalid OTP', statusCode: 400);
    }

    return const TokenModel(
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      expiresIn: 3600,
    );
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<UserModel> getCurrentUser() async {
    if (_currentUser == null) {
      throw ServerException(message: 'No user available', statusCode: 404);
    }
    return _currentUser!;
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    if (email.isEmpty) {
      throw ServerException(message: 'Email is required', statusCode: 400);
    }
  }

  UserModel _buildUser({
    required String phone,
    required String? email,
    required String fullName,
  }) {
    return UserModel(
      id: 'mock-user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      phone: phone,
      email: email,
      createdAt: DateTime.now().toIso8601String(),
    );
  }
}
