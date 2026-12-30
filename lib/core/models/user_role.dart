/// Sidebar modules inside the Admin Dashboard.
enum AdminModule {
  overview('Dashboard Overview', '/admin/overview'),
  students('Student Management', '/admin/students'),
  faculty('Faculty Management', '/admin/faculty'),
  departments('Department Management', '/admin/departments'),
  attendance('Attendance Monitoring', '/admin/attendance'),
  academics('Academic Performance', '/admin/academics'),
  certificates('Certificates & Internships', '/admin/certificates'),
  users('User Management', '/admin/users'),
  reports('Reports & Analytics', '/admin/reports'),
  settings('Settings', '/admin/settings');

  const AdminModule(this.label, this.routePath);

  final String label;
  final String routePath;
}

/// Verified user roles stored in the Supabase `profiles` table.
enum UserRole {
  admin('admin', 'Administrator'),
  principal('principal', 'Principal'),
  hod('hod', 'HOD'),
  tutor('tutor', 'Tutor'),
  student('student', 'Student');

  const UserRole(this.dbValue, this.displayName);

  final String dbValue;
  final String displayName;

  /// Parses a role string returned from Supabase `profiles.role`.
  static UserRole fromDbValue(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.dbValue == normalized) {
        return role;
      }
    }
    return UserRole.student;
  }

  /// Whether this role can enter any Admin Dashboard route.
  bool get canOpenAdminDashboard =>
      this == UserRole.admin || this == UserRole.principal;

  /// Whether this role has full create/update/delete permissions.
  bool get canModifyRecords => this == UserRole.admin;

  /// Principal is limited to read-only college-wide summaries, charts & reports.
  bool get isReadOnlyPrincipal => this == UserRole.principal;

  /// Returns the default home route for each role after login.
  String get homeRoute {
    switch (this) {
      case UserRole.admin:
      case UserRole.principal:
        return '/admin';
      case UserRole.hod:
        return '/hod';
      case UserRole.tutor:
        return '/tutor';
      case UserRole.student:
        return '/student';
    }
  }

  /// Enforces per-module access rules in Flutter alongside Supabase RLS.
  bool canAccessModule(AdminModule module) {
    if (this == UserRole.admin) {
      return true;
    }
    if (this == UserRole.principal) {
      return module == AdminModule.overview ||
          module == AdminModule.attendance ||
          module == AdminModule.academics ||
          module == AdminModule.reports;
    }
    return false;
  }
}
