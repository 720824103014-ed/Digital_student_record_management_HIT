import 'package:material_ui/material_ui.dart';

import '../../../core/models/department.dart';

/// Modal dialog to add or update a college academic department.
class DepartmentFormDialog extends StatefulWidget {
  const DepartmentFormDialog({super.key, this.existing});

  final DepartmentInfo? existing;

  @override
  State<DepartmentFormDialog> createState() => _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends State<DepartmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _hodController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.existing?.code ?? '');
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _hodController = TextEditingController(
      text: widget.existing?.hodName ?? '',
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _hodController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final e = widget.existing;
    final result = DepartmentInfo(
      id: e?.id ?? 'dept-${DateTime.now().microsecondsSinceEpoch}',
      code: _codeController.text.trim().toUpperCase(),
      name: _nameController.text.trim(),
      hodName: _hodController.text.trim(),
      totalStudents: e?.totalStudents ?? 120,
      totalFaculty: e?.totalFaculty ?? 10,
      avgAttendancePct: e?.avgAttendancePct ?? 86.0,
      avgCgpa: e?.avgCgpa ?? 8.0,
      activeInternships: e?.activeInternships ?? 12,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        isEdit ? 'Edit Department' : 'Add Department',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Department Code',
                  hintText: 'e.g. AIDS',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Department Name',
                  hintText: 'e.g. AI & Data Science',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hodController,
                decoration: const InputDecoration(
                  labelText: 'Head of Department (HOD)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? 'Save' : 'Create Department'),
        ),
      ],
    );
  }
}
