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
    this.phone,
    this.bio,
    this.isActive = true,
    this.isStaff = false,
    this.isSuperuser = false,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final bool isEmailVerified;
  final bool mfaEnabled;
  final String dateJoined;
  final String? avatarUrl;
  final String? phone;
  final String? bio;
  final bool isActive;
  final bool isStaff;
  final bool isSuperuser;

  String get fullName => '$firstName $lastName'.trim();
  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        email: json['email'] as String,
        firstName: json['first_name'] as String,
        lastName: json['last_name'] as String,
        isEmailVerified: (json['is_email_verified'] as bool?) ?? false,
        mfaEnabled: (json['mfa_enabled'] as bool?) ?? false,
        dateJoined: json['date_joined'] as String,
        avatarUrl: json['avatar_url'] as String?,
        phone: json['phone'] as String?,
        bio: json['bio'] as String?,
        isActive: (json['is_active'] as bool?) ?? true,
        isStaff: (json['is_staff'] as bool?) ?? false,
        isSuperuser: (json['is_superuser'] as bool?) ?? false,
      );

  AppUser copyWith({
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? phone,
    String? bio,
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
        phone: phone ?? this.phone,
        bio: bio ?? this.bio,
        isActive: isActive,
        isStaff: isStaff,
        isSuperuser: isSuperuser,
      );
}
