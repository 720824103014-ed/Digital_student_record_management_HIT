import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/report_filter.dart';
import '../../../core/models/student.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../widgets/student_form_dialog.dart';

/// Student Management module with search, academic filters, CRUD, and Excel export.
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
    required this.onExportFilteredStudents,
    this.initialSearchQuery = '',
  });

  final DashboardRepository repository;
  final bool isReadOnly;
  final ValueChanged<ReportFilter> onExportFilteredStudents;
  final String initialSearchQuery;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  late final TextEditingController _searchController;
  String _selectedDepartment = 'All';
  int? _selectedYear;
  String _selectedSection = 'All';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void didUpdateWidget(covariant StudentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSearchQuery != oldWidget.initialSearchQuery &&
        widget.initialSearchQuery.isNotEmpty) {
      _searchController.text = widget.initialSearchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddOrEditDialog({Student? existing}) async {
    final deptCodes = widget.repository.departments.map((d) => d.code).toList();
    final result = await showDialog<Student>(
      context: context,
      builder: (_) =>
          StudentFormDialog(departments: deptCodes, existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      await widget.repository.addStudent(result);
    } else {
      await widget.repository.updateStudent(result);
    }
  }

  Future<void> _confirmDelete(Student student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student Record?'),
        content: Text(
          'Remove ${student.name} (${student.registerNo}) from the directory?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await widget.repository.deleteStudent(student.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final query = _searchController.text.trim().toLowerCase();
        final filtered = widget.repository.students.where((s) {
          if (_selectedDepartment != 'All' &&
              s.department != _selectedDepartment) {
            return false;
          }
          if (_selectedYear != null && s.year != _selectedYear) {
            return false;
          }
          if (_selectedSection != 'All' && s.section != _selectedSection) {
            return false;
          }
          if (query.isNotEmpty &&
              !s.name.toLowerCase().contains(query) &&
              !s.registerNo.toLowerCase().contains(query) &&
              !s.email.toLowerCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionCard(
                title: 'Student Directory & Records',
                subtitle:
                    'Manage college student profiles, department enrollment, attendance, and CGPA',
                trailing: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        widget.onExportFilteredStudents(
                          ReportFilter(
                            department: _selectedDepartment,
                            year: _selectedYear,
                            section: _selectedSection,
                            reportType: ReportType.studentPerformance,
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 17),
                      label: const Text('Export .xlsx'),
                    ),
                    if (!widget.isReadOnly)
                      FilledButton.icon(
                        onPressed: () => _openAddOrEditDialog(),
                        icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                        label: const Text('Add Student'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              isDense: true,
                              hintText: 'Search name, reg no, email...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        SizedBox(
                          width: 160,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _selectedDepartment,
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
                                setState(() => _selectedDepartment = v);
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: _selectedYear,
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
                            onChanged: (v) => setState(() => _selectedYear = v),
                          ),
                        ),
                        SizedBox(
                          width: 145,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _selectedSection,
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
                                setState(() => _selectedSection = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Showing ${filtered.length} of ${widget.repository.students.length} student records',
                      style: AppTextStyles.cardSubtitle,
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          AppColors.surfaceTint,
                        ),
                        columns: [
                          const DataColumn(label: Text('Reg No')),
                          const DataColumn(label: Text('Student')),
                          const DataColumn(label: Text('Department')),
                          const DataColumn(label: Text('Year / Sec')),
                          const DataColumn(label: Text('Attendance')),
                          const DataColumn(label: Text('CGPA')),
                          const DataColumn(label: Text('Status')),
                          if (!widget.isReadOnly)
                            const DataColumn(label: Text('Actions')),
                        ],
                        rows: filtered.map((s) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  s.registerNo,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              DataCell(
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      s.email,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(Text(s.department)),
                              DataCell(Text('Year ${s.year} • ${s.section}')),
                              DataCell(
                                Text('${s.attendancePct.toStringAsFixed(1)}%'),
                              ),
                              DataCell(Text(s.cgpa.toStringAsFixed(2))),
                              DataCell(StatusBadge.fromStatus(s.status)),
                              if (!widget.isReadOnly)
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Edit Student',
                                        onPressed: () =>
                                            _openAddOrEditDialog(existing: s),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete Student',
                                        onPressed: () => _confirmDelete(s),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
