import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

class AuthState extends Equatable {
  final User? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isOnboardingComplete;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isOnboardingComplete = false,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? errorMessage,
    bool? isOnboardingComplete,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
    );
  }

  @override
  List<Object?> get props => [user, isLoading, errorMessage, isOnboardingComplete];
}
