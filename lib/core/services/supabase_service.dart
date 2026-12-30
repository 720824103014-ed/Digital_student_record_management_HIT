import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/auth_session.dart';
import '../models/certificate_record.dart';
import '../models/faculty.dart';
import '../models/student.dart';
import '../models/user_role.dart';

/// Handles optional Supabase initialization, server-side role verification,
/// PostgreSQL CRUD hooks, and Storage signed URL generation.
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  bool _initialized = false;

  bool get isLiveConnected =>
      _initialized && SupabaseConfig.isConfigured;

  SupabaseClient? get clientOrNull =>
      isLiveConnected ? Supabase.instance.client : null;

  /// Initializes Supabase if URL and anon key have been provided.
  Future<void> initializeIfConfigured() async {
    if (!SupabaseConfig.isConfigured || _initialized) {
      return;
    }
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabaseAnonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase initialization skipped/failed: $e');
      _initialized = false;
    }
  }

  /// Signs in with email/password and verifies the user's real role from the
  /// PostgreSQL `profiles` table (never trusting client dropdown state).
  Future<AuthSession?> signInAndVerifyRole({
    required String email,
    required String password,
  }) async {
    final client = clientOrNull;
    if (client == null) {
      return null;
    }
    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      return null;
    }
    return verifyCurrentUserRole();
  }

  /// Queries `public.profiles` for the authenticated Supabase Auth user ID.
  Future<AuthSession?> verifyCurrentUserRole() async {
    final client = clientOrNull;
    if (client == null) {
      return null;
    }
    final user = client.auth.currentUser;
    if (user == null) {
      return null;
    }
    final data = await client
        .from('profiles')
        .select(
          'id, full_name, email, role, department_code, avatar_path, is_active',
        )
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) {
      return null;
    }
    return AuthSession.fromProfileMap(data, verifiedViaSupabase: true);
  }

  Future<void> signOut() async {
    final client = clientOrNull;
    if (client != null) {
      await client.auth.signOut();
    }
  }

  /// Fetches students from PostgreSQL when connected.
  Future<List<Student>?> fetchStudents() async {
    final client = clientOrNull;
    if (client == null) return null;
    final rows = await client
        .from('students')
        .select()
        .order('register_no', ascending: true);
    return rows.map((row) => Student.fromJson(row)).toList();
  }

  /// Fetches faculty from PostgreSQL when connected.
  Future<List<FacultyMember>?> fetchFaculty() async {
    final client = clientOrNull;
    if (client == null) return null;
    final rows = await client
        .from('faculty')
        .select()
        .order('employee_id', ascending: true);
    return rows.map((row) => FacultyMember.fromJson(row)).toList();
  }

  /// Fetches certificates and internships from PostgreSQL when connected.
  Future<List<CertificateRecord>?> fetchCertificates() async {
    final client = clientOrNull;
    if (client == null) return null;
    final rows = await client
        .from('certificates_internships')
        .select()
        .order('created_at', ascending: false);
    return rows.map((row) => CertificateRecord.fromJson(row)).toList();
  }

  Future<void> upsertStudent(Student student) async {
    final client = clientOrNull;
    if (client == null) return;
    await client.from('students').upsert(student.toJson());
  }

  Future<void> deleteStudent(String studentId) async {
    final client = clientOrNull;
    if (client == null) return;
    await client.from('students').delete().eq('id', studentId);
  }

  Future<void> upsertFaculty(FacultyMember faculty) async {
    final client = clientOrNull;
    if (client == null) return;
    await client.from('faculty').upsert(faculty.toJson());
  }

  Future<void> deleteFaculty(String facultyId) async {
    final client = clientOrNull;
    if (client == null) return;
    await client.from('faculty').delete().eq('id', facultyId);
  }

  Future<void> updateCertificateStatus({
    required String certificateId,
    required VerificationStatus status,
    String? remarks,
  }) async {
    final client = clientOrNull;
    if (client == null) return;
    await client
        .from('certificates_internships')
        .update({'status': status.name, 'remarks': remarks})
        .eq('id', certificateId);
  }

  Future<void> updateUserRole({
    required String userId,
    required UserRole role,
    required bool isActive,
  }) async {
    final client = clientOrNull;
    if (client == null) return;
    await client
        .from('profiles')
        .update({'role': role.dbValue, 'is_active': isActive})
        .eq('id', userId);
  }

  /// Generates a short-lived signed URL for PDF or image files in Supabase Storage.
  Future<String?> createSignedStorageUrl({
    required String bucket,
    required String path,
    int expiresInSeconds = 3600,
  }) async {
    final client = clientOrNull;
    if (client == null || path.isEmpty) {
      return null;
    }
    return client.storage
        .from(bucket)
        .createSignedUrl(path, expiresInSeconds);
  }
}
