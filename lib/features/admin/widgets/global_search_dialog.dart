import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_role.dart';
import '../../../core/services/dashboard_repository.dart';

/// Quick search dialog across college students, faculty members, and departments.
class GlobalSearchDialog extends StatefulWidget {
  const GlobalSearchDialog({
    super.key,
    required this.repository,
    required this.onNavigateModule,
  });

  final DashboardRepository repository;
  final void Function(AdminModule module, String query) onNavigateModule;

  @override
  State<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends State<GlobalSearchDialog> {
  final _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final matchedStudents = widget.repository.students
        .where(
          (s) =>
              q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.registerNo.toLowerCase().contains(q) ||
              s.department.toLowerCase().contains(q),
        )
        .take(5)
        .toList();

    final matchedFaculty = widget.repository.faculty
        .where(
          (f) =>
              q.isEmpty ||
              f.name.toLowerCase().contains(q) ||
              f.employeeId.toLowerCase().contains(q) ||
              f.department.toLowerCase().contains(q),
        )
        .take(4)
        .toList();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Search Students & Faculty',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _queryController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Type name, register no, employee ID, or department...',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STUDENTS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (matchedStudents.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No matching students found.'),
                      )
                    else
                      for (final s in matchedStudents)
                        ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primaryLight,
                            child: Icon(
                              Icons.person_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                          title: Text('${s.name} (${s.registerNo})'),
                          subtitle: Text(
                            '${s.department} • Year ${s.year}-${s.section} • CGPA ${s.cgpa.toStringAsFixed(2)}',
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onNavigateModule(
                              AdminModule.students,
                              s.registerNo,
                            );
                          },
                        ),
                    const Divider(height: 20),
                    const Text(
                      'FACULTY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (matchedFaculty.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No matching faculty found.'),
                      )
                    else
                      for (final f in matchedFaculty)
                        ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.tealBg,
                            child: Icon(
                              Icons.badge_rounded,
                              size: 18,
                              color: AppColors.teal,
                            ),
                          ),
                          title: Text('${f.name} (${f.employeeId})'),
                          subtitle: Text('${f.department} • ${f.designation}'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onNavigateModule(
                              AdminModule.faculty,
                              f.employeeId,
                            );
                          },
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
