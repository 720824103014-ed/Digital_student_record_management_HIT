import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/faculty.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../widgets/faculty_form_dialog.dart';

/// Faculty Management module for HODs, Professors, and Tutors.
class FacultyScreen extends StatefulWidget {
  const FacultyScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
    this.initialSearchQuery = '',
  });

  final DashboardRepository repository;
  final bool isReadOnly;
  final String initialSearchQuery;

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen> {
  late final TextEditingController _searchController;
  String _selectedDepartment = 'All';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void didUpdateWidget(covariant FacultyScreen oldWidget) {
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

  Future<void> _openForm({FacultyMember? existing}) async {
    final deptCodes = widget.repository.departments.map((d) => d.code).toList();
    final result = await showDialog<FacultyMember>(
      context: context,
      builder: (_) =>
          FacultyFormDialog(departments: deptCodes, existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      await widget.repository.addFaculty(result);
    } else {
      await widget.repository.updateFaculty(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final q = _searchController.text.trim().toLowerCase();
        final list = widget.repository.faculty.where((f) {
          if (_selectedDepartment != 'All' &&
              f.department != _selectedDepartment) {
            return false;
          }
          if (q.isNotEmpty &&
              !f.name.toLowerCase().contains(q) &&
              !f.employeeId.toLowerCase().contains(q) &&
              !f.designation.toLowerCase().contains(q)) {
            return false;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            title: 'Faculty Directory',
            subtitle:
                'Manage college teaching staff, HOD assignments, and course loads',
            trailing: widget.isReadOnly
                ? null
                : FilledButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Faculty'),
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
                      width: 260,
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Search faculty name, ID, role...',
                          prefixIcon: Icon(Icons.search_rounded, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    SizedBox(
                      width: 165,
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
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceTint,
                    ),
                    columns: [
                      const DataColumn(label: Text('Emp ID')),
                      const DataColumn(label: Text('Name')),
                      const DataColumn(label: Text('Department')),
                      const DataColumn(label: Text('Designation')),
                      const DataColumn(label: Text('Courses')),
                      const DataColumn(label: Text('Phone')),
                      const DataColumn(label: Text('Status')),
                      if (!widget.isReadOnly)
                        const DataColumn(label: Text('Actions')),
                    ],
                    rows: list.map((f) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              f.employeeId,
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
                                  f.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  f.email,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(f.department)),
                          DataCell(Text(f.designation)),
                          DataCell(Text('${f.coursesCount}')),
                          DataCell(Text(f.phone)),
                          DataCell(StatusBadge.fromStatus(f.status)),
                          if (!widget.isReadOnly)
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Edit Faculty',
                                    onPressed: () => _openForm(existing: f),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete Faculty',
                                    onPressed: () =>
                                        widget.repository.deleteFaculty(f.id),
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
        );
      },
    );
  }
}
