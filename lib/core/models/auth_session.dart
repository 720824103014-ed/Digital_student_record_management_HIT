import 'user_role.dart';

/// Represents an authenticated user whose role has been verified.
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.verifiedViaSupabase,
    this.departmentCode,
    this.avatarPath,
    this.isActive = true,
  });

  final String userId;
  final String fullName;
  final String email;
  final UserRole role;
  final bool verifiedViaSupabase;
  final String? departmentCode;
  final String? avatarPath;
  final bool isActive;

  factory AuthSession.fromProfileMap(
    Map<String, dynamic> map, {
    required bool verifiedViaSupabase,
  }) {
    return AuthSession(
      userId: (map['id'] ?? '').toString(),
      fullName: (map['full_name'] ?? 'College User').toString(),
      email: (map['email'] ?? '').toString(),
      role: UserRole.fromDbValue(map['role']?.toString()),
      verifiedViaSupabase: verifiedViaSupabase,
      departmentCode: map['department_code']?.toString(),
      avatarPath: map['avatar_path']?.toString(),
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }

  AuthSession copyWith({
    String? userId,
    String? fullName,
    String? email,
    UserRole? role,
    bool? verifiedViaSupabase,
    String? departmentCode,
    String? avatarPath,
    bool? isActive,
  }) {
    return AuthSession(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      verifiedViaSupabase: verifiedViaSupabase ?? this.verifiedViaSupabase,
      departmentCode: departmentCode ?? this.departmentCode,
      avatarPath: avatarPath ?? this.avatarPath,
      isActive: isActive ?? this.isActive,
    );
  }
}
