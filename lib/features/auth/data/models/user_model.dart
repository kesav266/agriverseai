import '../../domain/entities/user.dart';

class UserModel {
  final String id;
  final String? firebaseUid;
  final String fullName;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String languagePreference;
  final String role;
  final String? state;
  final String? district;
  final bool isActive;
  final bool onboardingComplete;
  final String createdAt;

  const UserModel({
    required this.id,
    this.firebaseUid,
    required this.fullName,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.languagePreference = 'en',
    this.role = 'farmer',
    this.state,
    this.district,
    this.isActive = true,
    this.onboardingComplete = false,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      firebaseUid: json['firebase_uid'] as String?,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      languagePreference: json['language_pref'] as String? ?? 'en',
      role: json['role'] as String? ?? 'farmer',
      state: json['state'] as String?,
      district: json['district'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      onboardingComplete: json['onboarding_complete'] as bool? ?? false,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'avatar_url': avatarUrl,
      'language_pref': languagePreference,
      'role': role,
      'state': state,
      'district': district,
      'is_active': isActive,
      'onboarding_complete': onboardingComplete,
      'created_at': createdAt,
    };
  }

  User toEntity() {
    return User(
      id: id,
      firebaseUid: firebaseUid,
      fullName: fullName,
      phone: phone,
      email: email,
      avatarUrl: avatarUrl,
      languagePreference: languagePreference,
      role: _parseRole(role),
      state: state,
      district: district,
      isActive: isActive,
      onboardingComplete: onboardingComplete,
      createdAt: DateTime.parse(createdAt),
    );
  }

  static UserRole _parseRole(String role) {
    return switch (role) {
      'admin' => UserRole.admin,
      'officer' => UserRole.officer,
      _ => UserRole.farmer,
    };
  }
}
