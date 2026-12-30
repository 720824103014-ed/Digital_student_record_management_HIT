import 'package:flutter/foundation.dart';

import '../data/sample_college_data.dart';
import '../models/activity_notification.dart';
import '../models/attendance_record.dart';
import '../models/certificate_record.dart';
import '../models/department.dart';
import '../models/faculty.dart';
import '../models/report_filter.dart';
import '../models/student.dart';
import '../models/user_role.dart';
import 'supabase_service.dart';

/// Central reactive data store for the Smart Student Hub Admin Dashboard.
///
/// Uses realistic sample data initially and syncs with Supabase PostgreSQL
/// automatically once [SupabaseService.isLiveConnected] is true.
class DashboardRepository extends ChangeNotifier {
  DashboardRepository({SupabaseService? supabaseService})
    : _supabase = supabaseService ?? SupabaseService.instance {
    _departments = SampleCollegeData.initialDepartments();
    _students = SampleCollegeData.initialStudents();
    _faculty = SampleCollegeData.initialFaculty();
    _certificates = SampleCollegeData.initialCertificates();
    _monthlyTrends = SampleCollegeData.monthlyTrends();
    _attendanceLogs = SampleCollegeData.initialAttendanceLogs();
    _approvalRequests = SampleCollegeData.initialApprovalRequests();
    _activities = SampleCollegeData.initialActivities();
    _notifications = SampleCollegeData.initialNotifications();
    _userAccounts = SampleCollegeData.initialUserAccounts();
  }

  final SupabaseService _supabase;

  late List<DepartmentInfo> _departments;
  late List<Student> _students;
  late List<FacultyMember> _faculty;
  late List<CertificateRecord> _certificates;
  late List<MonthlyPerformancePoint> _monthlyTrends;
  late List<AttendanceLogItem> _attendanceLogs;
  late List<ApprovalRequest> _approvalRequests;
  late List<ActivityItem> _activities;
  late List<AppNotification> _notifications;
  late List<ManagedUserAccount> _userAccounts;

  String _institutionName = 'National Institute of Engineering & Technology';
  String _academicYear = '2026 - 2027 (Odd Semester)';
  double _attendanceAlertThreshold = 75.0;
  bool _emailAlertsEnabled = true;
  bool _autoVerifyInternships = false;
  bool _isSyncing = false;

  List<DepartmentInfo> get departments => List.unmodifiable(_departments);
  List<Student> get students => List.unmodifiable(_students);
  List<FacultyMember> get faculty => List.unmodifiable(_faculty);
  List<CertificateRecord> get certificates => List.unmodifiable(_certificates);
  List<MonthlyPerformancePoint> get monthlyTrends =>
      List.unmodifiable(_monthlyTrends);
  List<AttendanceLogItem> get attendanceLogs =>
      List.unmodifiable(_attendanceLogs);
  List<ApprovalRequest> get approvalRequests =>
      List.unmodifiable(_approvalRequests);
  List<ActivityItem> get activities => List.unmodifiable(_activities);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<ManagedUserAccount> get userAccounts => List.unmodifiable(_userAccounts);

  String get institutionName => _institutionName;
  String get academicYear => _academicYear;
  double get attendanceAlertThreshold => _attendanceAlertThreshold;
  bool get emailAlertsEnabled => _emailAlertsEnabled;
  bool get autoVerifyInternships => _autoVerifyInternships;
  bool get isSyncing => _isSyncing;

  // College-wide KPI summaries (uses department aggregate totals when sample data
  // represents thousands of students, and adapts dynamically as records change).
  int get totalStudents {
    final deptSum = _departments.fold<int>(
      0,
      (sum, d) => sum + d.totalStudents,
    );
    return deptSum > 0 ? deptSum : _students.length;
  }

  int get totalFaculty {
    final deptSum = _departments.fold<int>(
      0,
      (sum, d) => sum + d.totalFaculty,
    );
    return deptSum > 0 ? deptSum : _faculty.length;
  }

  int get totalDepartments => _departments.length;

  double get overallAttendancePct {
    if (_departments.isEmpty) {
      if (_students.isEmpty) return 0;
      return _students.fold<double>(0, (s, st) => s + st.attendancePct) /
          _students.length;
    }
    final weighted = _departments.fold<double>(
      0,
      (sum, d) => sum + (d.avgAttendancePct * d.totalStudents),
    );
    return totalStudents == 0 ? 0 : weighted / totalStudents;
  }

  double get averageCgpa {
    if (_departments.isEmpty) {
      if (_students.isEmpty) return 0;
      return _students.fold<double>(0, (s, st) => s + st.cgpa) /
          _students.length;
    }
    final weighted = _departments.fold<double>(
      0,
      (sum, d) => sum + (d.avgCgpa * d.totalStudents),
    );
    return totalStudents == 0 ? 0 : weighted / totalStudents;
  }

  int get pendingVerificationsCount => _certificates
      .where((c) => c.status == VerificationStatus.pending)
      .length;

  int get activeInternshipsCount {
    final deptInternships = _departments.fold<int>(
      0,
      (sum, d) => sum + d.activeInternships,
    );
    return deptInternships > 0
        ? deptInternships
        : _certificates
              .where((c) => c.category == CertificateCategory.internship)
              .length;
  }

  int get pendingApprovalsCount =>
      _approvalRequests.where((r) => r.status == 'Pending').length;

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  List<String> get departmentCodes => [
    'All',
    ..._departments.map((d) => d.code),
  ];

  /// Attempts to refresh data from Supabase when configured.
  Future<void> syncFromSupabase() async {
    if (!_supabase.isLiveConnected) return;
    _isSyncing = true;
    notifyListeners();
    try {
      final remoteStudents = await _supabase.fetchStudents();
      if (remoteStudents != null && remoteStudents.isNotEmpty) {
        _students = remoteStudents;
      }
      final remoteFaculty = await _supabase.fetchFaculty();
      if (remoteFaculty != null && remoteFaculty.isNotEmpty) {
        _faculty = remoteFaculty;
      }
      final remoteCerts = await _supabase.fetchCertificates();
      if (remoteCerts != null && remoteCerts.isNotEmpty) {
        _certificates = remoteCerts;
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // --- Student CRUD ---
  Future<void> addStudent(Student student) async {
    _students = [student, ..._students];
    _adjustDepartmentStudentCount(student.department, 1);
    _prependActivity(
      title: 'Added student ${student.name}',
      subtitle:
          '${student.registerNo} • ${student.department} Year ${student.year}-${student.section}',
      category: 'Students',
    );
    notifyListeners();
    await _supabase.upsertStudent(student);
  }

  Future<void> updateStudent(Student updated) async {
    _students = _students
        .map((s) => s.id == updated.id ? updated : s)
        .toList();
    _prependActivity(
      title: 'Updated student ${updated.name}',
      subtitle: '${updated.registerNo} profile & academic record updated',
      category: 'Students',
    );
    notifyListeners();
    await _supabase.upsertStudent(updated);
  }

  Future<void> deleteStudent(String id) async {
    final target = _students.where((s) => s.id == id).firstOrNull;
    _students = _students.where((s) => s.id != id).toList();
    if (target != null) {
      _adjustDepartmentStudentCount(target.department, -1);
      _prependActivity(
        title: 'Removed student ${target.name}',
        subtitle: '${target.registerNo} removed from ${target.department}',
        category: 'Students',
      );
    }
    notifyListeners();
    await _supabase.deleteStudent(id);
  }

  // --- Faculty CRUD ---
  Future<void> addFaculty(FacultyMember member) async {
    _faculty = [member, ..._faculty];
    _adjustDepartmentFacultyCount(member.department, 1);
    _prependActivity(
      title: 'Added faculty ${member.name}',
      subtitle: '${member.employeeId} • ${member.department}',
      category: 'Faculty',
    );
    notifyListeners();
    await _supabase.upsertFaculty(member);
  }

  Future<void> updateFaculty(FacultyMember updated) async {
    _faculty = _faculty
        .map((f) => f.id == updated.id ? updated : f)
        .toList();
    _prependActivity(
      title: 'Updated faculty ${updated.name}',
      subtitle: '${updated.employeeId} • ${updated.designation}',
      category: 'Faculty',
    );
    notifyListeners();
    await _supabase.upsertFaculty(updated);
  }

  Future<void> deleteFaculty(String id) async {
    final target = _faculty.where((f) => f.id == id).firstOrNull;
    _faculty = _faculty.where((f) => f.id != id).toList();
    if (target != null) {
      _adjustDepartmentFacultyCount(target.department, -1);
      _prependActivity(
        title: 'Removed faculty ${target.name}',
        subtitle: '${target.employeeId} removed from ${target.department}',
        category: 'Faculty',
      );
    }
    notifyListeners();
    await _supabase.deleteFaculty(id);
  }

  // --- Department CRUD ---
  void addDepartment(DepartmentInfo dept) {
    _departments = [..._departments, dept];
    _prependActivity(
      title: 'Created department ${dept.code}',
      subtitle: '${dept.name} (HOD: ${dept.hodName})',
      category: 'Departments',
    );
    notifyListeners();
  }

  void updateDepartment(DepartmentInfo updated) {
    _departments = _departments
        .map((d) => d.id == updated.id ? updated : d)
        .toList();
    _prependActivity(
      title: 'Updated department ${updated.code}',
      subtitle: 'HOD: ${updated.hodName}',
      category: 'Departments',
    );
    notifyListeners();
  }

  void deleteDepartment(String id) {
    final target = _departments.where((d) => d.id == id).firstOrNull;
    _departments = _departments.where((d) => d.id != id).toList();
    if (target != null) {
      _prependActivity(
        title: 'Removed department ${target.code}',
        subtitle: target.name,
        category: 'Departments',
      );
    }
    notifyListeners();
  }

  // --- Certificates & Internships Verification ---
  Future<void> updateCertificateStatus({
    required String id,
    required VerificationStatus status,
    String? remarks,
  }) async {
    CertificateRecord? target;
    _certificates = _certificates.map((c) {
      if (c.id == id) {
        target = c.copyWith(status: status, remarks: remarks);
        return target!;
      }
      return c;
    }).toList();

    if (target != null) {
      _prependActivity(
        title:
            '${target!.category == CertificateCategory.internship ? "Internship" : "Certificate"} ${status.name}',
        subtitle: '${target!.studentName} • ${target!.title}',
        category: 'Verification',
      );
    }
    notifyListeners();
    await _supabase.updateCertificateStatus(
      certificateId: id,
      status: status,
      remarks: remarks,
    );
  }

  // --- Approval Requests ---
  void resolveApprovalRequest(String id, {required bool approved}) {
    ApprovalRequest? resolved;
    _approvalRequests = _approvalRequests.map((req) {
      if (req.id == id) {
        resolved = req.copyWith(status: approved ? 'Approved' : 'Rejected');
        return resolved!;
      }
      return req;
    }).toList();

    if (resolved != null) {
      _prependActivity(
        title: '${resolved!.requestType} ${approved ? "approved" : "rejected"}',
        subtitle: '${resolved!.requesterName} (${resolved!.department})',
        category: 'Approval',
      );
    }
    notifyListeners();
  }

  // --- Notifications ---
  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  // --- User Role Management ---
  Future<void> updateManagedUser({
    required String userId,
    required UserRole role,
    required bool isActive,
  }) async {
    ManagedUserAccount? target;
    _userAccounts = _userAccounts.map((u) {
      if (u.id == userId) {
        target = u.copyWith(role: role, isActive: isActive);
        return target!;
      }
      return u;
    }).toList();

    if (target != null) {
      _prependActivity(
        title: 'Updated user permissions',
        subtitle:
            '${target!.fullName} -> ${role.displayName} (${isActive ? "Active" : "Suspended"})',
        category: 'Users',
      );
    }
    notifyListeners();
    await _supabase.updateUserRole(
      userId: userId,
      role: role,
      isActive: isActive,
    );
  }

  // --- Settings ---
  void updateSettings({
    String? institutionName,
    String? academicYear,
    double? attendanceAlertThreshold,
    bool? emailAlertsEnabled,
    bool? autoVerifyInternships,
  }) {
    if (institutionName != null) _institutionName = institutionName;
    if (academicYear != null) _academicYear = academicYear;
    if (attendanceAlertThreshold != null) {
      _attendanceAlertThreshold = attendanceAlertThreshold;
    }
    if (emailAlertsEnabled != null) _emailAlertsEnabled = emailAlertsEnabled;
    if (autoVerifyInternships != null) {
      _autoVerifyInternships = autoVerifyInternships;
    }
    _prependActivity(
      title: 'System settings saved',
      subtitle: 'Academic configuration updated',
      category: 'Settings',
    );
    notifyListeners();
  }

  // --- Filtered datasets for Reports & Excel Export ---
  List<Student> filterStudents(ReportFilter filter) {
    return _students.where((s) {
      if (filter.department != 'All' && s.department != filter.department) {
        return false;
      }
      if (filter.year != null && s.year != filter.year) {
        return false;
      }
      if (filter.section != 'All' && s.section != filter.section) {
        return false;
      }
      if (filter.startDate != null &&
          s.enrolledDate.isBefore(_dateOnly(filter.startDate!))) {
        return false;
      }
      if (filter.endDate != null &&
          s.enrolledDate.isAfter(_endOfDay(filter.endDate!))) {
        return false;
      }
      return true;
    }).toList();
  }

  List<AttendanceLogItem> filterAttendanceLogs(ReportFilter filter) {
    return _attendanceLogs.where((a) {
      if (filter.department != 'All' && a.department != filter.department) {
        return false;
      }
      if (filter.year != null && a.year != filter.year) {
        return false;
      }
      if (filter.section != 'All' && a.section != filter.section) {
        return false;
      }
      if (filter.startDate != null &&
          a.date.isBefore(_dateOnly(filter.startDate!))) {
        return false;
      }
      if (filter.endDate != null &&
          a.date.isAfter(_endOfDay(filter.endDate!))) {
        return false;
      }
      return true;
    }).toList();
  }

  List<CertificateRecord> filterCertificates(ReportFilter filter) {
    return _certificates.where((c) {
      if (filter.department != 'All' && c.department != filter.department) {
        return false;
      }
      if (filter.year != null && c.year != filter.year) {
        return false;
      }
      if (filter.section != 'All' && c.section != filter.section) {
        return false;
      }
      if (filter.startDate != null &&
          c.submittedDate.isBefore(_dateOnly(filter.startDate!))) {
        return false;
      }
      if (filter.endDate != null &&
          c.submittedDate.isAfter(_endOfDay(filter.endDate!))) {
        return false;
      }
      return true;
    }).toList();
  }

  void _adjustDepartmentStudentCount(String deptCode, int delta) {
    _departments = _departments.map((d) {
      if (d.code == deptCode) {
        final next = (d.totalStudents + delta).clamp(0, 100000);
        return d.copyWith(totalStudents: next);
      }
      return d;
    }).toList();
  }

  void _adjustDepartmentFacultyCount(String deptCode, int delta) {
    _departments = _departments.map((d) {
      if (d.code == deptCode) {
        final next = (d.totalFaculty + delta).clamp(0, 100000);
        return d.copyWith(totalFaculty: next);
      }
      return d;
    }).toList();
  }

  void _prependActivity({
    required String title,
    required String subtitle,
    required String category,
  }) {
    final item = ActivityItem(
      id: 'act-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      timestampLabel: 'Just now',
      category: category,
    );
    _activities = [item, ..._activities].take(12).toList();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime _endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59);
}
