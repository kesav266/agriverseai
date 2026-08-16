import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/service_mode_provider.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/services/secure_storage.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/mock_auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import 'auth_state.dart';

// ── Data Source Providers ──

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final useMockServices = ref.watch(mockServicesEnabledProvider);
  if (useMockServices) {
    return MockAuthRemoteDataSource();
  }

  return AuthRemoteDataSourceImpl(client: ref.watch(dioProvider));
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl(storage: ref.watch(secureStorageProvider));
});

// ── Repository Provider ──

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ── Use Case Providers ──

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final verifyOtpUseCaseProvider = Provider<VerifyOtpUseCase>((ref) {
  return VerifyOtpUseCase(ref.watch(authRepositoryProvider));
});

final forgotPasswordUseCaseProvider = Provider<ForgotPasswordUseCase>((ref) {
  return ForgotPasswordUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

// ── State Provider ──

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerUseCaseProvider),
    verifyOtpUseCase: ref.watch(verifyOtpUseCaseProvider),
    forgotPasswordUseCase: ref.watch(forgotPasswordUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    getCurrentUserUseCase: ref.watch(getCurrentUserUseCaseProvider),
    logger: ref.watch(loggerProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final AppLogger _logger;

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required VerifyOtpUseCase verifyOtpUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required AppLogger logger,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _verifyOtpUseCase = verifyOtpUseCase,
       _forgotPasswordUseCase = forgotPasswordUseCase,
       _logoutUseCase = logoutUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       _logger = logger,
       super(const AuthState());

  Future<void> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _loginUseCase.callWithPhone(
      phone: phone,
      password: password,
    );

    await result.fold<Future<void>>(
      (failure) async {
        _logger.error('Login failed', failure.message);
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (_) async {
        _logger.info('Login successful');
        await _fetchCurrentUser();
      },
    );
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _loginUseCase.callWithEmail(
      email: email,
      password: password,
    );

    await result.fold<Future<void>>(
      (failure) async {
        _logger.error('Login failed', failure.message);
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (_) async {
        _logger.info('Login successful');
        await _fetchCurrentUser();
      },
    );
  }

  Future<String?> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _registerUseCase(
      fullName: fullName,
      phone: phone,
      password: password,
      email: email,
    );

    return result.fold(
      (failure) {
        _logger.error('Registration failed', failure.message);
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return null;
      },
      (verificationId) {
        _logger.info('Registration successful, OTP sent');
        state = state.copyWith(isLoading: false);
        return verificationId;
      },
    );
  }

  Future<bool> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _verifyOtpUseCase(
      verificationId: verificationId,
      otp: otp,
    );

    return result.fold(
      (failure) {
        _logger.error('OTP verification failed', failure.message);
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      },
      (_) async {
        _logger.info('OTP verified successfully');
        await _fetchCurrentUser();
        return true;
      },
    );
  }

  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _forgotPasswordUseCase(email: email);

    result.fold(
      (failure) {
        _logger.error('Forgot password failed', failure.message);
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (_) {
        _logger.info('Forgot password requested');
        state = state.copyWith(isLoading: false);
      },
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _logoutUseCase();
    _logger.info('User logged out');
    state = const AuthState();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    await _fetchCurrentUser();
  }

  void setOnboardingComplete() {
    state = state.copyWith(isOnboardingComplete: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> _fetchCurrentUser() async {
    final result = await _getCurrentUserUseCase();

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, clearUser: true);
      },
      (user) {
        state = state.copyWith(
          user: user,
          isLoading: false,
          isOnboardingComplete: user.onboardingComplete,
        );
      },
    );
  }
}
