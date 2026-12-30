import 'package:flutter/foundation.dart';

import '../models/auth_session.dart';
import '../models/user_role.dart';
import 'supabase_service.dart';

/// Holds the active authenticated user session and enforces verified roles.
///
/// When Supabase is configured, the user's role is always fetched from the
/// `profiles` table in PostgreSQL (never trusted from a UI dropdown).
/// When running in Sample Data Mode, developers can preview each role's access
/// permissions (Admin, Principal read-only, HOD, Tutor, Student).
class AuthRoleService extends ChangeNotifier {
  AuthRoleService({
    SupabaseService? supabaseService,
    AuthSession? initialSession,
  }) : _supabase = supabaseService ?? SupabaseService.instance,
       _session =
           initialSession ??
           const AuthSession(
             userId: 'demo-admin-01',
             fullName: 'Dr. Ramesh Kumar',
             email: 'admin@smartstudenthub.edu',
             role: UserRole.admin,
             verifiedViaSupabase: false,
             departmentCode: 'ALL',
           );

  final SupabaseService _supabase;
  AuthSession? _session;
  bool _isCheckingRole = false;
  String? _authError;

  AuthSession? get currentSession => _session;
  UserRole? get currentRole => _session?.role;
  bool get isAuthenticated => _session != null && _session!.isActive;
  bool get isCheckingRole => _isCheckingRole;
  String? get authError => _authError;
  bool get isLiveSupabase => _supabase.isLiveConnected;

  bool get canMutateAdminData =>
      isAuthenticated && (_session?.role.canModifyRecords ?? false);

  bool get isReadOnlyPrincipal =>
      isAuthenticated && (_session?.role.isReadOnlyPrincipal ?? false);

  /// Refreshes the verified role directly from Supabase if connected.
  Future<void> refreshVerifiedSession() async {
    if (!_supabase.isLiveConnected) {
      return;
    }
    _isCheckingRole = true;
    _authError = null;
    notifyListeners();
    try {
      _session = await _supabase.verifyCurrentUserRole();
    } catch (e) {
      _authError = 'Role verification failed: $e';
      _session = null;
    } finally {
      _isCheckingRole = false;
      notifyListeners();
    }
  }

  /// Logs in via Supabase Auth (or demo session when Supabase is not configured).
  Future<bool> signIn({
    required String email,
    required String password,
    UserRole demoRoleFallback = UserRole.admin,
  }) async {
    _isCheckingRole = true;
    _authError = null;
    notifyListeners();

    try {
      if (_supabase.isLiveConnected) {
        final verified = await _supabase.signInAndVerifyRole(
          email: email,
          password: password,
        );
        if (verified == null || !verified.isActive) {
          _authError =
              'Account is missing an active profile role in Supabase.';
          _session = null;
          return false;
        }
        _session = verified;
        return true;
      }

      // Sample Data Mode login simulation (for testing before Supabase setup).
      _session = _sampleSessionForRole(
        demoRoleFallback,
        overrideEmail: email.trim().isEmpty ? null : email.trim(),
      );
      return true;
    } catch (e) {
      _authError = e.toString();
      return false;
    } finally {
      _isCheckingRole = false;
      notifyListeners();
    }
  }

  /// Allows testing RBAC behavior in Sample Data Mode without live Supabase.
  void switchDemoRole(UserRole role) {
    if (_supabase.isLiveConnected) {
      return;
    }
    _session = _sampleSessionForRole(role);
    _authError = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _supabase.signOut();
    _session = null;
    _authError = null;
    notifyListeners();
  }

  AuthSession _sampleSessionForRole(UserRole role, {String? overrideEmail}) {
    switch (role) {
      case UserRole.admin:
        return AuthSession(
          userId: 'demo-admin-01',
          fullName: 'Dr. Ramesh Kumar',
          email: overrideEmail ?? 'admin@smartstudenthub.edu',
          role: UserRole.admin,
          verifiedViaSupabase: false,
          departmentCode: 'ALL',
        );
      case UserRole.principal:
        return AuthSession(
          userId: 'demo-principal-01',
          fullName: 'Dr. S. Padmanabhan',
          email: overrideEmail ?? 'principal@smartstudenthub.edu',
          role: UserRole.principal,
          verifiedViaSupabase: false,
          departmentCode: 'ALL',
        );
      case UserRole.hod:
        return AuthSession(
          userId: 'demo-hod-01',
          fullName: 'Dr. Kavitha Raman',
          email: overrideEmail ?? 'hod.cse@smartstudenthub.edu',
          role: UserRole.hod,
          verifiedViaSupabase: false,
          departmentCode: 'CSE',
        );
      case UserRole.tutor:
        return AuthSession(
          userId: 'demo-tutor-01',
          fullName: 'Prof. Deepika Nair',
          email: overrideEmail ?? 'tutor.it@smartstudenthub.edu',
          role: UserRole.tutor,
          verifiedViaSupabase: false,
          departmentCode: 'IT',
        );
      case UserRole.student:
        return AuthSession(
          userId: 'demo-student-01',
          fullName: 'Aarav Sharma',
          email: overrideEmail ?? 'aarav.sharma@college.edu',
          role: UserRole.student,
          verifiedViaSupabase: false,
          departmentCode: 'CSE',
        );
    }
  }
}
