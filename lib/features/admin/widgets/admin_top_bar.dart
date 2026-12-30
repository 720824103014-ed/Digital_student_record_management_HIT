import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/auth_session.dart';
import '../../../core/models/user_role.dart';

/// Top navigation bar featuring global search, notifications, profile menu,
/// role simulation indicator (in Sample Mode), and quick logout.
class AdminTopBar extends StatelessWidget {
  const AdminTopBar({
    super.key,
    required this.currentModule,
    required this.session,
    required this.unreadNotificationsCount,
    required this.isCompact,
    required this.isLiveSupabase,
    required this.onOpenDrawer,
    required this.onOpenSearch,
    required this.onOpenNotifications,
    required this.onDownloadReport,
    required this.onSwitchDemoRole,
    required this.onLogout,
  });

  final AdminModule currentModule;
  final AuthSession session;
  final int unreadNotificationsCount;
  final bool isCompact;
  final bool isLiveSupabase;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenNotifications;
  final VoidCallback onDownloadReport;
  final ValueChanged<UserRole> onSwitchDemoRole;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showExpandedActions = screenWidth >= 1240;
    final showSubtitle = screenWidth >= 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 22,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (isCompact) ...[
            IconButton(
              onPressed: onOpenDrawer,
              tooltip: 'Open Navigation Menu',
              icon: const Icon(Icons.menu_rounded),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      currentModule.label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (session.role.isReadOnlyPrincipal)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Read-Only (Principal)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      )
                    else if (!isLiveSupabase && showSubtitle)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Sample Data Mode',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                  ],
                ),
                if (showSubtitle)
                  const Text(
                    'College Administration, Analytics & Academic Governance',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (showExpandedActions) ...[
            SizedBox(
              width: 220,
              child: InkWell(
                onTap: onOpenSearch,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search students & faculty...',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ] else ...[
            IconButton(
              onPressed: onOpenSearch,
              tooltip: 'Search students & faculty',
              icon: const Icon(Icons.search_rounded),
            ),
          ],
          if (showExpandedActions) ...[
            OutlinedButton.icon(
              onPressed: onDownloadReport,
              icon: const Icon(Icons.download_rounded, size: 17),
              label: const Text('Excel Report'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ] else ...[
            IconButton(
              onPressed: onDownloadReport,
              tooltip: 'Download Excel Report',
              icon: const Icon(Icons.download_rounded, color: AppColors.primary),
            ),
          ],
          Stack(
            children: [
              IconButton(
                onPressed: onOpenNotifications,
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined),
              ),
              if (unreadNotificationsCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$unreadNotificationsCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            tooltip: 'Profile & Role Switcher',
            offset: const Offset(0, 44),
            onSelected: (value) {
              if (value == 'logout') {
                onLogout();
                return;
              }
              if (value.startsWith('role:')) {
                final roleName = value.substring(5);
                final role = UserRole.fromDbValue(roleName);
                onSwitchDemoRole(role);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${session.email} (${session.role.displayName})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLiveSupabase) ...[
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    'TEST ROLE ACCESS (SAMPLE MODE)',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                for (final role in UserRole.values)
                  PopupMenuItem<String>(
                    value: 'role:${role.dbValue}',
                    child: Row(
                      children: [
                        Icon(
                          role == session.role
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          size: 16,
                          color: role == session.role
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text('Preview as ${role.displayName}'),
                      ],
                    ),
                  ),
              ],
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      session.fullName.isNotEmpty
                          ? session.fullName[0].toUpperCase()
                          : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showExpandedActions) ...[
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          session.fullName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          session.role.displayName,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (showSubtitle) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onLogout,
              tooltip: 'Logout',
              icon: const Icon(
                Icons.logout_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
