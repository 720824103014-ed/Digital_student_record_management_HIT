import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_role.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// User Management screen for administering `profiles` roles and status.
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
  });

  final DashboardRepository repository;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionCard(
                title: 'Role-Based Access Control Policy',
                subtitle:
                    'Verified against PostgreSQL `profiles.role` via Supabase Auth & RLS',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: const [
                    _RoleRuleTile(
                      role: 'Admin',
                      summary:
                          'Full read/write access across students, faculty, departments, users, certificates, and Excel reports.',
                      color: AppColors.primary,
                      bg: AppColors.primaryLight,
                    ),
                    _RoleRuleTile(
                      role: 'Principal',
                      summary:
                          'Read-only access to college-wide summaries, charts, and Excel reports. Cannot add, edit, or delete records.',
                      color: AppColors.warning,
                      bg: AppColors.warningBg,
                    ),
                    _RoleRuleTile(
                      role: 'HOD / Tutor / Student',
                      summary:
                          'Restricted to their own dashboards only. Direct Admin navigation displays Access Denied.',
                      color: AppColors.danger,
                      bg: AppColors.dangerBg,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'User Accounts & Role Assignments',
                subtitle:
                    'Manage user access levels stored in the Supabase `profiles` table',
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceTint,
                    ),
                    columns: const [
                      DataColumn(label: Text('User')),
                      DataColumn(label: Text('Department')),
                      DataColumn(label: Text('Verified Role')),
                      DataColumn(label: Text('Last Active')),
                      DataColumn(label: Text('Account Status')),
                    ],
                    rows: repository.userAccounts.map((u) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  u.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  u.email,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(u.department)),
                          DataCell(
                            isReadOnly
                                ? StatusBadge.fromStatus(u.role.displayName)
                                : DropdownButton<UserRole>(
                                    value: u.role,
                                    underline: const SizedBox.shrink(),
                                    items: UserRole.values
                                        .map(
                                          (r) => DropdownMenuItem(
                                            value: r,
                                            child: Text(r.displayName),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (nextRole) {
                                      if (nextRole != null) {
                                        repository.updateManagedUser(
                                          userId: u.id,
                                          role: nextRole,
                                          isActive: u.isActive,
                                        );
                                      }
                                    },
                                  ),
                          ),
                          DataCell(Text(u.lastLoginLabel)),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StatusBadge.fromStatus(
                                  u.isActive ? 'Active' : 'Suspended',
                                ),
                                if (!isReadOnly) ...[
                                  const SizedBox(width: 6),
                                  Switch(
                                    value: u.isActive,
                                    onChanged: (val) =>
                                        repository.updateManagedUser(
                                          userId: u.id,
                                          role: u.role,
                                          isActive: val,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoleRuleTile extends StatelessWidget {
  const _RoleRuleTile({
    required this.role,
    required this.summary,
    required this.color,
    required this.bg,
  });

  final String role;
  final String summary;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(label: role, color: color, backgroundColor: bg),
          const SizedBox(height: 8),
          Text(
            summary,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
