import 'user_role.dart';

/// Recent activity item shown on the Dashboard Overview.
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestampLabel,
    required this.category,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestampLabel;
  final String category;
}

/// Pending approval item (e.g., certificate verification, OD/leave, role request).
class ApprovalRequest {
  const ApprovalRequest({
    required this.id,
    required this.requesterName,
    required this.requesterRole,
    required this.department,
    required this.requestType,
    required this.summary,
    required this.submittedLabel,
    this.status = 'Pending',
  });

  final String id;
  final String requesterName;
  final String requesterRole;
  final String department;
  final String requestType;
  final String summary;
  final String submittedLabel;
  final String status;

  ApprovalRequest copyWith({String? status}) {
    return ApprovalRequest(
      id: id,
      requesterName: requesterName,
      requesterRole: requesterRole,
      department: department,
      requestType: requestType,
      summary: summary,
      submittedLabel: submittedLabel,
      status: status ?? this.status,
    );
  }
}

/// Top-bar notification entry.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.category,
    required this.targetModule,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String category;
  final AdminModule targetModule;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      category: category,
      targetModule: targetModule,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// User account entry in User Management (backed by Supabase `profiles`).
class ManagedUserAccount {
  const ManagedUserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.isActive,
    required this.lastLoginLabel,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String department;
  final bool isActive;
  final String lastLoginLabel;

  ManagedUserAccount copyWith({
    UserRole? role,
    String? department,
    bool? isActive,
  }) {
    return ManagedUserAccount(
      id: id,
      fullName: fullName,
      email: email,
      role: role ?? this.role,
      department: department ?? this.department,
      isActive: isActive ?? this.isActive,
      lastLoginLabel: lastLoginLabel,
    );
  }
}
