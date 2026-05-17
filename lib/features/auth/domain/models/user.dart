/// Authenticated user profile from the IAM service.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.isEmailVerified,
    required this.mfaEnabled,
    required this.dateJoined,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final bool isEmailVerified;
  final bool mfaEnabled;
  final String dateJoined;
  final String? avatarUrl;

  String get fullName => '$firstName $lastName'.trim();

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        email: json['email'] as String,
        firstName: json['first_name'] as String,
        lastName: json['last_name'] as String,
        isEmailVerified: json['is_email_verified'] as bool,
        mfaEnabled: json['mfa_enabled'] as bool,
        dateJoined: json['date_joined'] as String,
        avatarUrl: json['avatar_url'] as String?,
      );

  AppUser copyWith({
    String? firstName,
    String? lastName,
    String? avatarUrl,
    bool? mfaEnabled,
  }) =>
      AppUser(
        id: id,
        email: email,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        isEmailVerified: isEmailVerified,
        mfaEnabled: mfaEnabled ?? this.mfaEnabled,
        dateJoined: dateJoined,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );
}
