import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/auth_session.dart';
import '../../core/models/user_role.dart';

/// Placeholder home screen for future HOD, Tutor, and Student dashboards.
///
/// Includes a direct navigation test button to `/admin` so developers can
/// verify that unauthorized roles see the "Access Denied" guard immediately.
class RoleDashboardPlaceholderScreen extends StatelessWidget {
  const RoleDashboardPlaceholderScreen({
    super.key,
    required this.session,
    required this.onTryOpenAdmin,
    required this.onLogout,
  });

  final AuthSession session;
  final VoidCallback onTryOpenAdmin;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final role = session.role;
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        backgroundColor: AppColors.sidebarBg,
        foregroundColor: Colors.white,
        title: Text('${role.displayName} Dashboard (Placeholder)'),
        actions: [
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            label: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _iconForRole(role),
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${role.displayName} Dashboard',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Signed in as ${session.fullName} (${session.email})\n'
                  'Department: ${session.departmentCode ?? "General"}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'This placeholder marks the future integration point for the '
                  'HOD, Tutor, and Student dashboards. Admin Dashboard routes '
                  'are guarded against this role.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onTryOpenAdmin,
                      icon: const Icon(Icons.lock_outline_rounded),
                      label: const Text('Test Direct Admin Navigation'),
                    ),
                    FilledButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: const Text('Back to Sign In'),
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

  IconData _iconForRole(UserRole role) {
    switch (role) {
      case UserRole.hod:
        return Icons.account_balance_rounded;
      case UserRole.tutor:
        return Icons.co_present_rounded;
      case UserRole.student:
        return Icons.person_outline_rounded;
      case UserRole.admin:
      case UserRole.principal:
        return Icons.admin_panel_settings_rounded;
    }
  }
}
