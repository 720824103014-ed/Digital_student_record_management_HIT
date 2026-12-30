import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/user_role.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/charts/attendance_performance_chart.dart';
import '../../../core/widgets/charts/department_distribution_chart.dart';
import '../../../core/widgets/kpi_stat_card.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// Main Overview screen showing college KPIs, charts, approvals, and activity.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
    required this.onNavigateModule,
    required this.onQuickExportReport,
  });

  final DashboardRepository repository;
  final bool isReadOnly;
  final ValueChanged<AdminModule> onNavigateModule;
  final VoidCallback onQuickExportReport;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 1024;
            final kpiColumns = width >= 1280
                ? 4
                : width >= 760
                ? 3
                : width >= 480
                ? 2
                : 1;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBanner(isDesktop),
                  const SizedBox(height: 20),
                  _buildKpiGrid(kpiColumns, width),
                  const SizedBox(height: 20),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _buildChartsCard()),
                        const SizedBox(width: 20),
                        Expanded(flex: 4, child: _buildDistributionCard()),
                      ],
                    )
                  else ...[
                    _buildChartsCard(),
                    const SizedBox(height: 16),
                    _buildDistributionCard(),
                  ],
                  const SizedBox(height: 20),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPendingApprovalsCard(context)),
                        const SizedBox(width: 20),
                        Expanded(child: _buildRecentActivitiesCard()),
                      ],
                    )
                  else ...[
                    _buildPendingApprovalsCard(context),
                    const SizedBox(height: 16),
                    _buildRecentActivitiesCard(),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeaderBanner(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                repository.institutionName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Academic Year: ${repository.academicYear} • '
                '${isReadOnly ? "Principal Read-Only Analytics View" : "Full Administrative Control"}',
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onQuickExportReport,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download Excel Report'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.sidebarBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => onNavigateModule(AdminModule.reports),
                icon: const Icon(Icons.filter_alt_outlined, size: 18),
                label: const Text('Custom Filters'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF60A5FA)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(int columns, double width) {
    final cards = [
      KpiStatCard(
        title: 'Total Students',
        value: _formatInt(repository.totalStudents),
        subtitle: 'Across ${repository.totalDepartments} UG/PG departments',
        icon: Icons.groups_rounded,
        accentColor: AppColors.primary,
        accentBgColor: AppColors.primaryLight,
        trendLabel: '+4.2%',
        onTap: isReadOnly ? null : () => onNavigateModule(AdminModule.students),
      ),
      KpiStatCard(
        title: 'Total Faculty',
        value: _formatInt(repository.totalFaculty),
        subtitle: 'Professors, HODs & Tutors',
        icon: Icons.badge_rounded,
        accentColor: AppColors.teal,
        accentBgColor: AppColors.tealBg,
        trendLabel: '96% Active',
        onTap: isReadOnly ? null : () => onNavigateModule(AdminModule.faculty),
      ),
      KpiStatCard(
        title: 'Total Departments',
        value: '${repository.totalDepartments}',
        subtitle: 'Engineering & Technology streams',
        icon: Icons.account_balance_rounded,
        accentColor: AppColors.purple,
        accentBgColor: AppColors.purpleBg,
        onTap: isReadOnly
            ? null
            : () => onNavigateModule(AdminModule.departments),
      ),
      KpiStatCard(
        title: 'Overall Attendance',
        value: '${repository.overallAttendancePct.toStringAsFixed(1)}%',
        subtitle: 'Target threshold: >= ${repository.attendanceAlertThreshold.toInt()}%',
        icon: Icons.fact_check_rounded,
        accentColor: AppColors.success,
        accentBgColor: AppColors.successBg,
        trendLabel: 'On Track',
        onTap: () => onNavigateModule(AdminModule.attendance),
      ),
      KpiStatCard(
        title: 'Average CGPA',
        value: repository.averageCgpa.toStringAsFixed(2),
        subtitle: 'College-wide cumulative GPA',
        icon: Icons.auto_graph_rounded,
        accentColor: AppColors.info,
        accentBgColor: AppColors.infoBg,
        trendLabel: '+0.14',
        onTap: () => onNavigateModule(AdminModule.academics),
      ),
      KpiStatCard(
        title: 'Pending Verifications',
        value: '${repository.pendingVerificationsCount}',
        subtitle: 'Certificates & docs in Storage',
        icon: Icons.pending_actions_rounded,
        accentColor: AppColors.warning,
        accentBgColor: AppColors.warningBg,
        trendLabel: repository.pendingVerificationsCount > 0
            ? 'Action Needed'
            : 'Clear',
        trendPositive: repository.pendingVerificationsCount == 0,
        onTap: isReadOnly
            ? null
            : () => onNavigateModule(AdminModule.certificates),
      ),
      KpiStatCard(
        title: 'Active Internships',
        value: '${repository.activeInternshipsCount}',
        subtitle: 'Industry placements & training',
        icon: Icons.work_outline_rounded,
        accentColor: AppColors.primaryDark,
        accentBgColor: AppColors.primaryLight,
        trendLabel: 'Verified',
        onTap: isReadOnly
            ? null
            : () => onNavigateModule(AdminModule.certificates),
      ),
    ];

    final spacing = 16.0;
    final itemWidth = (width - (width >= 1024 ? 48 : 32) - spacing * (columns - 1)) /
        columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: cards
          .map(
            (card) => SizedBox(
              width: columns == 1 ? double.infinity : itemWidth.clamp(220, 420),
              child: card,
            ),
          )
          .toList(),
    );
  }

  Widget _buildChartsCard() {
    return SectionCard(
      title: 'Attendance & Academic Performance',
      subtitle:
          'Tap points or switch between monthly attendance trends and department CGPA',
      child: AttendancePerformanceChart(
        monthlyTrends: repository.monthlyTrends,
        departments: repository.departments,
      ),
    );
  }

  Widget _buildDistributionCard() {
    return SectionCard(
      title: 'Department-wise Distribution',
      subtitle: 'Tap any department to inspect student share',
      child: DepartmentDistributionChart(departments: repository.departments),
    );
  }

  Widget _buildPendingApprovalsCard(BuildContext context) {
    final requests = repository.approvalRequests;
    return SectionCard(
      title: 'Pending Approval Requests',
      subtitle: isReadOnly
          ? 'Read-only preview (Principal cannot modify approvals)'
          : 'Review certificate, internship, and academic requests',
      trailing: StatusBadge.fromStatus(
        '${repository.pendingApprovalsCount} Pending',
      ),
      child: requests.isEmpty
          ? const Text('No pending approval requests.')
          : Column(
              children: requests.map((req) {
                final isPending = req.status == 'Pending';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              req.requestType,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          StatusBadge.fromStatus(req.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${req.requesterName} • ${req.requesterRole} (${req.department})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        req.summary,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              req.submittedLabel,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (isPending && !isReadOnly)
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        repository.resolveApprovalRequest(
                                          req.id,
                                          approved: false,
                                        ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.danger,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        repository.resolveApprovalRequest(
                                          req.id,
                                          approved: true,
                                        ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: const Text('Approve'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildRecentActivitiesCard() {
    final activities = repository.activities.take(6).toList();
    return SectionCard(
      title: 'Recent Activities',
      subtitle: 'Live college administrative and academic audit feed',
      child: Column(
        children: activities.map((act) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        act.title,
                        style: AppTextStyles.tableCell,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        act.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  act.timestampLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatInt(int value) {
    final raw = value.toString();
    if (raw.length <= 3) return raw;
    final head = raw.substring(0, raw.length - 3);
    final tail = raw.substring(raw.length - 3);
    return '$head,$tail';
  }
}
