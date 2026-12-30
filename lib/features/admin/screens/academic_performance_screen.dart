import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/charts/attendance_performance_chart.dart';
import '../../../core/widgets/kpi_stat_card.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// Academic Performance screen displaying CGPA analytics and student rankings.
class AcademicPerformanceScreen extends StatelessWidget {
  const AcademicPerformanceScreen({super.key, required this.repository});

  final DashboardRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final sortedByCgpa = [...repository.students]
          ..sort((a, b) => b.cgpa.compareTo(a.cgpa));
        final topPerformers = sortedByCgpa.take(5).toList();
        final needsSupport = repository.students
            .where((s) => s.cgpa < 7.5 || s.attendancePct < 75)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: 240,
                    child: KpiStatCard(
                      title: 'College Avg CGPA',
                      value: repository.averageCgpa.toStringAsFixed(2),
                      subtitle: 'Weighted across all departments',
                      icon: Icons.school_rounded,
                      accentColor: AppColors.primary,
                      accentBgColor: AppColors.primaryLight,
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: KpiStatCard(
                      title: 'Top Performers (>= 8.5)',
                      value:
                          '${repository.students.where((s) => s.cgpa >= 8.5).length}',
                      subtitle: 'Dean\'s Merit List sample count',
                      icon: Icons.emoji_events_rounded,
                      accentColor: AppColors.success,
                      accentBgColor: AppColors.successBg,
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: KpiStatCard(
                      title: 'Academic Support Needed',
                      value: '${needsSupport.length}',
                      subtitle: 'CGPA < 7.5 or Attendance < 75%',
                      icon: Icons.support_agent_rounded,
                      accentColor: AppColors.warning,
                      accentBgColor: AppColors.warningBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Department CGPA & Monthly Performance',
                subtitle:
                    'Toggle between Attendance Trend and Dept CGPA comparisons',
                child: AttendancePerformanceChart(
                  monthlyTrends: repository.monthlyTrends,
                  departments: repository.departments,
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Top Performing Students',
                subtitle: 'Highest cumulative GPA across departments',
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceTint,
                    ),
                    columns: const [
                      DataColumn(label: Text('Reg No')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Department')),
                      DataColumn(label: Text('Year / Sec')),
                      DataColumn(label: Text('Attendance %')),
                      DataColumn(label: Text('CGPA')),
                      DataColumn(label: Text('Standing')),
                    ],
                    rows: topPerformers.map((s) {
                      return DataRow(
                        cells: [
                          DataCell(Text(s.registerNo)),
                          DataCell(Text(s.name)),
                          DataCell(Text(s.department)),
                          DataCell(Text('Y${s.year}-${s.section}')),
                          DataCell(Text('${s.attendancePct.toStringAsFixed(1)}%')),
                          DataCell(
                            Text(
                              s.cgpa.toStringAsFixed(2),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          DataCell(StatusBadge.fromStatus(s.status)),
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
