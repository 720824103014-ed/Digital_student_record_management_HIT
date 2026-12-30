import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_role.dart';

/// Dark navy-blue navigation sidebar containing all 11 Admin Dashboard items.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.selectedModule,
    required this.currentRole,
    required this.pendingVerificationsCount,
    required this.onSelectModule,
    required this.onLogout,
    this.isDrawer = false,
  });

  final AdminModule selectedModule;
  final UserRole currentRole;
  final int pendingVerificationsCount;
  final ValueChanged<AdminModule> onSelectModule;
  final VoidCallback onLogout;
  final bool isDrawer;

  static IconData iconForModule(AdminModule module) {
    switch (module) {
      case AdminModule.overview:
        return Icons.dashboard_rounded;
      case AdminModule.students:
        return Icons.people_alt_rounded;
      case AdminModule.faculty:
        return Icons.badge_rounded;
      case AdminModule.departments:
        return Icons.account_balance_rounded;
      case AdminModule.attendance:
        return Icons.fact_check_rounded;
      case AdminModule.academics:
        return Icons.insights_rounded;
      case AdminModule.certificates:
        return Icons.workspace_premium_rounded;
      case AdminModule.users:
        return Icons.manage_accounts_rounded;
      case AdminModule.reports:
        return Icons.assessment_rounded;
      case AdminModule.settings:
        return Icons.settings_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      color: AppColors.sidebarBg,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.sidebarActive,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smart Student Hub',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'College Admin Portal',
                          style: TextStyle(
                            color: AppColors.sidebarMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isDrawer)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.sidebarText,
                      ),
                    ),
                ],
              ),
            ),
            const Divider(color: AppColors.sidebarDivider, height: 1),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                itemCount: AdminModule.values.length,
                itemBuilder: (context, index) {
                  final module = AdminModule.values[index];
                  final isSelected = module == selectedModule;
                  final isRestricted = !currentRole.canAccessModule(module);
                  final showBadge =
                      module == AdminModule.certificates &&
                      pendingVerificationsCount > 0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: isSelected
                          ? AppColors.sidebarActive
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        onTap: () {
                          if (isDrawer) {
                            Navigator.of(context).pop();
                          }
                          onSelectModule(module);
                        },
                        borderRadius: BorderRadius.circular(11),
                        hoverColor: AppColors.sidebarSurface,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                iconForModule(module),
                                size: 20,
                                color: isSelected
                                    ? Colors.white
                                    : isRestricted
                                    ? AppColors.sidebarMuted
                                    : AppColors.sidebarText,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  module.label,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : isRestricted
                                        ? AppColors.sidebarMuted
                                        : AppColors.sidebarText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (showBadge)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.warning,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$pendingVerificationsCount',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.white,
                                    ),
                                  ),
                                )
                              else if (isRestricted)
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 15,
                                  color: AppColors.sidebarMuted,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: AppColors.sidebarDivider, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Material(
                color: AppColors.sidebarSurface,
                borderRadius: BorderRadius.circular(11),
                child: InkWell(
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    onLogout();
                  },
                  borderRadius: BorderRadius.circular(11),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 20,
                          color: Color(0xFFFCA5A5),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
