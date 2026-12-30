import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/user_role.dart';

/// Shown whenever an unauthorized user (e.g., HOD, Tutor, Student, or a
/// Principal accessing restricted write/management pages) attempts to open a
/// restricted Admin Dashboard route.
class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({
    super.key,
    required this.verifiedRole,
    required this.attemptedPageTitle,
    required this.onReturnHome,
    required this.onLogout,
  });

  final UserRole verifiedRole;
  final String attemptedPageTitle;
  final VoidCallback onReturnHome;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.dangerBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.gpp_bad_rounded,
                    color: AppColors.danger,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Access Denied',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You do not have permission to open "$attemptedPageTitle".',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    _explanationForRole(verifiedRole),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onLogout,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Switch / Logout'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onReturnHome,
                        icon: const Icon(Icons.dashboard_rounded, size: 18),
                        label: Text(
                          verifiedRole.canOpenAdminDashboard
                              ? 'Reports Overview'
                              : '${verifiedRole.displayName} Home',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _explanationForRole(UserRole role) {
    switch (role) {
      case UserRole.principal:
        return 'Verified role: Principal. Principal accounts have read-only access to college-wide summaries, charts, and Excel reports only.';
      case UserRole.hod:
        return 'Verified role: HOD. HOD accounts are restricted to the HOD Dashboard and cannot access the Admin Dashboard.';
      case UserRole.tutor:
        return 'Verified role: Tutor. Tutor accounts are restricted to the Tutor Dashboard and cannot access the Admin Dashboard.';
      case UserRole.student:
        return 'Verified role: Student. Student accounts are restricted to the Student Dashboard and cannot access the Admin Dashboard.';
      case UserRole.admin:
        return 'Verified role: Administrator.';
    }
  }
}
