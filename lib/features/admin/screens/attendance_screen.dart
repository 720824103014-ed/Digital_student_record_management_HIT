import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/report_filter.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/charts/attendance_performance_chart.dart';
import '../../../core/widgets/kpi_stat_card.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// Attendance Monitoring screen with trend chart, filters, and low-attendance watchlist.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.repository,
    required this.onExportAttendance,
  });

  final DashboardRepository repository;
  final ValueChanged<ReportFilter> onExportAttendance;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String _department = 'All';
  int? _year;
  String _section = 'All';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final filter = ReportFilter(
          department: _department,
          year: _year,
          section: _section,
          reportType: ReportType.attendanceSummary,
        );
        final logs = widget.repository.filterAttendanceLogs(filter);
        final threshold = widget.repository.attendanceAlertThreshold;
        final belowThreshold = logs
            .where((l) => l.percentage < threshold)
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
                    width: 250,
                    child: KpiStatCard(
                      title: 'College-wide Attendance',
                      value:
                          '${widget.repository.overallAttendancePct.toStringAsFixed(1)}%',
                      subtitle: 'Current semester average',
                      icon: Icons.fact_check_rounded,
                      accentColor: AppColors.success,
                      accentBgColor: AppColors.successBg,
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: KpiStatCard(
                      title: 'Below ${threshold.toInt()}% Alert',
                      value: '${belowThreshold.length}',
                      subtitle: 'Students requiring tutor follow-up',
                      icon: Icons.warning_amber_rounded,
                      accentColor: AppColors.warning,
                      accentBgColor: AppColors.warningBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Monthly Attendance Trend',
                subtitle: 'Semester attendance trajectory across all streams',
                child: AttendancePerformanceChart(
                  monthlyTrends: widget.repository.monthlyTrends,
                  departments: widget.repository.departments,
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Student Attendance Register',
                subtitle:
                    'Filter attendance records by department, year, and section',
                trailing: FilledButton.icon(
                  onPressed: () => widget.onExportAttendance(filter),
                  icon: const Icon(Icons.download_rounded, size: 17),
                  label: const Text('Export Attendance .xlsx'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 160,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _department,
                            decoration: const InputDecoration(
                              isDense: true,
                              labelText: 'Department',
                              border: OutlineInputBorder(),
                            ),
                            items: widget.repository.departmentCodes
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(
                                      d,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _department = v);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: _year,
                            decoration: const InputDecoration(
                              isDense: true,
                              labelText: 'Year',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(
                                  'All Years',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem<int?>(
                                value: 1,
                                child: Text('Year 1'),
                              ),
                              DropdownMenuItem<int?>(
                                value: 2,
                                child: Text('Year 2'),
                              ),
                              DropdownMenuItem<int?>(
                                value: 3,
                                child: Text('Year 3'),
                              ),
                              DropdownMenuItem<int?>(
                                value: 4,
                                child: Text('Year 4'),
                              ),
                            ],
                            onChanged: (v) => setState(() => _year = v),
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _section,
                            decoration: const InputDecoration(
                              isDense: true,
                              labelText: 'Section',
                              border: OutlineInputBorder(),
                            ),
                            items: const ['All', 'A', 'B', 'C']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      s == 'All' ? 'All Sec' : 'Sec $s',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _section = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          AppColors.surfaceTint,
                        ),
                        columns: const [
                          DataColumn(label: Text('Reg No')),
                          DataColumn(label: Text('Student Name')),
                          DataColumn(label: Text('Dept / Year-Sec')),
                          DataColumn(label: Text('Last Updated')),
                          DataColumn(label: Text('Attended / Total')),
                          DataColumn(label: Text('Percentage')),
                          DataColumn(label: Text('Status')),
                        ],
                        rows: logs.map((item) {
                          return DataRow(
                            cells: [
                              DataCell(Text(item.registerNo)),
                              DataCell(Text(item.studentName)),
                              DataCell(
                                Text(
                                  '${item.department} • Y${item.year}-${item.section}',
                                ),
                              ),
                              DataCell(
                                Text(
                                  DateFormat('dd MMM yyyy').format(item.date),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${item.classesAttended}/${item.totalClasses}',
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${item.percentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: item.percentage < threshold
                                        ? AppColors.danger
                                        : AppColors.success,
                                  ),
                                ),
                              ),
                              DataCell(StatusBadge.fromStatus(item.status)),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
