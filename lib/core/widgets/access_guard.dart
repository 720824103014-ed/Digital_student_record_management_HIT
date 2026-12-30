import 'package:material_ui/material_ui.dart';

import '../../features/auth/access_denied_screen.dart';
import '../models/user_role.dart';
import '../services/auth_role_service.dart';

/// Enforces verified Supabase/session role permissions before rendering any
/// Admin Dashboard screen or module.
class AdminAccessGuard extends StatelessWidget {
  const AdminAccessGuard({
    super.key,
    required this.authService,
    required this.attemptedModule,
    required this.child,
    required this.onUnauthenticated,
    required this.onNavigateToRoleHome,
    required this.onLogout,
  });

  final AuthRoleService authService;
  final AdminModule attemptedModule;
  final Widget child;
  final Widget onUnauthenticated;
  final void Function(UserRole role) onNavigateToRoleHome;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final session = authService.currentSession;
    if (session == null || !session.isActive) {
      return onUnauthenticated;
    }

    final role = session.role;
    if (!role.canOpenAdminDashboard || !role.canAccessModule(attemptedModule)) {
      return AccessDeniedScreen(
        verifiedRole: role,
        attemptedPageTitle: attemptedModule.label,
        onReturnHome: () => onNavigateToRoleHome(role),
        onLogout: onLogout,
      );
    }

    return child;
  }
}
