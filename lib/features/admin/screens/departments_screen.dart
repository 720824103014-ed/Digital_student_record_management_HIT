import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/department.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/widgets/section_card.dart';
import '../widgets/department_form_dialog.dart';

/// Department Management module displaying department stats and HOD leadership.
class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
  });

  final DashboardRepository repository;
  final bool isReadOnly;

  Future<void> _openForm(
    BuildContext context, {
    DepartmentInfo? existing,
  }) async {
    final result = await showDialog<DepartmentInfo>(
      context: context,
      builder: (_) => DepartmentFormDialog(existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      repository.addDepartment(result);
    } else {
      repository.updateDepartment(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            title: 'Academic Departments',
            subtitle:
                'Overview of college streams, HOD assignment, enrollment, and performance',
            trailing: isReadOnly
                ? null
                : FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_business_rounded, size: 18),
                    label: const Text('Add Department'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                  ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 980
                    ? 3
                    : constraints.maxWidth >= 620
                    ? 2
                    : 1;
                const spacing = 16.0;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: repository.departments.map((d) {
                    return SizedBox(
                      width: columns == 1 ? double.infinity : cardWidth,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    d.code,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (!isReadOnly) ...[
                                  IconButton(
                                    tooltip: 'Edit Department',
                                    onPressed: () =>
                                        _openForm(context, existing: d),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete Department',
                                    onPressed: () =>
                                        repository.deleteDepartment(d.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              d.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'HOD: ${d.hodName}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Divider(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _metricChip('Students', '${d.totalStudents}'),
                                _metricChip('Faculty', '${d.totalFaculty}'),
                                _metricChip(
                                  'Attendance',
                                  '${d.avgAttendancePct.toStringAsFixed(1)}%',
                                ),
                                _metricChip(
                                  'Avg CGPA',
                                  d.avgCgpa.toStringAsFixed(2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _metricChip(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
