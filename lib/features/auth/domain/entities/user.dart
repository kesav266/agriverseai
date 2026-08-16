import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String? firebaseUid;
  final String fullName;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String languagePreference;
  final UserRole role;
  final String? state;
  final String? district;
  final bool isActive;
  final bool onboardingComplete;
  final DateTime createdAt;

  const User({
    required this.id,
    this.firebaseUid,
    required this.fullName,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.languagePreference = 'en',
    this.role = UserRole.farmer,
    this.state,
    this.district,
    this.isActive = true,
    this.onboardingComplete = false,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        firebaseUid,
        fullName,
        phone,
        email,
        avatarUrl,
        languagePreference,
        role,
        state,
        district,
        isActive,
        onboardingComplete,
        createdAt,
      ];
}

enum UserRole { farmer, officer, admin }
