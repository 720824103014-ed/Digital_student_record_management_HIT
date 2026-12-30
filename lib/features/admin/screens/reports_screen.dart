import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/report_filter.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/services/excel_export_service.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// Reports & Analytics screen with multi-criteria filtering and `.xlsx` export.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.repository,
    this.exportService = const ExcelExportService(),
  });

  final DashboardRepository repository;
  final ExcelExportService exportService;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportFilter _filter = const ReportFilter();
  bool _isExporting = false;
  ExcelExportResult? _lastExport;

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_filter.startDate ?? DateTime(2024, 1, 1))
        : (_filter.endDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      _filter = isStart
          ? _filter.copyWith(startDate: picked)
          : _filter.copyWith(endDate: picked);
    });
  }

  Future<void> _downloadExcel() async {
    setState(() => _isExporting = true);
    try {
      final result = await widget.exportService.exportReport(
        repository: widget.repository,
        filter: _filter,
      );
      if (!mounted) return;
      setState(() => _lastExport = result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Exported ${result.fileName} (${result.exportedRowCount} rows)',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Excel export failed: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMM yyyy');
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final students = widget.repository.filterStudents(_filter);
        final attendance = widget.repository.filterAttendanceLogs(_filter);
        final certificates = widget.repository.filterCertificates(_filter);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionCard(
                title: 'College Reports & Excel (.xlsx) Export',
                subtitle:
                    'Filter college-wide metrics by department, year, section, and date range',
                trailing: FilledButton.icon(
                  onPressed: _isExporting ? null : _downloadExcel,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    _isExporting ? 'Generating...' : 'Download Excel Report',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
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
                          width: 270,
                          child: DropdownButtonFormField<ReportType>(
                            isExpanded: true,
                            initialValue: _filter.reportType,
                            decoration: const InputDecoration(
                              isDense: true,
                              labelText: 'Report Type',
                              border: OutlineInputBorder(),
                            ),
                            items: ReportType.values
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(
                                      t.label,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(
                                  () => _filter = _filter.copyWith(
                                    reportType: v,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 160,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _filter.department,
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
                              if (v != null) {
                                setState(
                                  () => _filter = _filter.copyWith(
                                    department: v,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: _filter.year,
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
                            onChanged: (v) => setState(
                              () => _filter = _filter.copyWith(
                                year: v,
                                clearYear: v == null,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _filter.section,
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
                              if (v != null) {
                                setState(
                                  () => _filter = _filter.copyWith(section: v),
                                );
                              }
                            },
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _pickDate(isStart: true),
                          icon: const Icon(Icons.date_range_rounded, size: 17),
                          label: Text(
                            _filter.startDate == null
                                ? 'From Date'
                                : dateFmt.format(_filter.startDate!),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _pickDate(isStart: false),
                          icon: const Icon(Icons.event_rounded, size: 17),
                          label: Text(
                            _filter.endDate == null
                                ? 'To Date'
                                : dateFmt.format(_filter.endDate!),
                          ),
                        ),
                        if (_filter.startDate != null ||
                            _filter.endDate != null ||
                            _filter.department != 'All' ||
                            _filter.year != null ||
                            _filter.section != 'All')
                          TextButton(
                            onPressed: () => setState(
                              () => _filter = ReportFilter(
                                reportType: _filter.reportType,
                              ),
                            ),
                            child: const Text('Reset Filters'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        StatusBadge(
                          label: '${students.length} Students matched',
                          color: AppColors.primaryDark,
                          backgroundColor: AppColors.primaryLight,
                        ),
                        StatusBadge(
                          label: '${attendance.length} Attendance logs matched',
                          color: AppColors.success,
                          backgroundColor: AppColors.successBg,
                        ),
                        StatusBadge(
                          label: '${certificates.length} Certificates matched',
                          color: AppColors.purple,
                          backgroundColor: AppColors.purpleBg,
                        ),
                      ],
                    ),
                    if (_lastExport != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Last Excel export: ${_lastExport!.fileName} '
                          '(${_lastExport!.bytes.length} bytes'
                          '${_lastExport!.savedPath != null ? " • Saved to: ${_lastExport!.savedPath}" : ""})',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Filtered Report Preview',
                subtitle: 'Records included in your `.xlsx` workbook export',
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceTint,
                    ),
                    columns: const [
                      DataColumn(label: Text('Reg No')),
                      DataColumn(label: Text('Student Name')),
                      DataColumn(label: Text('Department')),
                      DataColumn(label: Text('Year / Sec')),
                      DataColumn(label: Text('Attendance %')),
                      DataColumn(label: Text('CGPA')),
                      DataColumn(label: Text('Status')),
                    ],
                    rows: students.map((s) {
                      return DataRow(
                        cells: [
                          DataCell(Text(s.registerNo)),
                          DataCell(Text(s.name)),
                          DataCell(Text(s.department)),
                          DataCell(Text('Y${s.year}-${s.section}')),
                          DataCell(Text('${s.attendancePct.toStringAsFixed(1)}%')),
                          DataCell(Text(s.cgpa.toStringAsFixed(2))),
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
