import 'package:material_ui/material_ui.dart';

import '../../../core/models/student.dart';

/// Modal dialog to add or edit a student record.
class StudentFormDialog extends StatefulWidget {
  const StudentFormDialog({
    super.key,
    required this.departments,
    this.existing,
  });

  final List<String> departments;
  final Student? existing;

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _regController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _attendanceController;
  late final TextEditingController _cgpaController;

  late String _department;
  late int _year;
  late String _section;
  late String _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _regController = TextEditingController(text: e?.registerNo ?? '');
    _nameController = TextEditingController(text: e?.name ?? '');
    _emailController = TextEditingController(text: e?.email ?? '');
    _attendanceController = TextEditingController(
      text: (e?.attendancePct ?? 90.0).toStringAsFixed(1),
    );
    _cgpaController = TextEditingController(
      text: (e?.cgpa ?? 8.2).toStringAsFixed(2),
    );
    _department = e?.department ?? widget.departments.first;
    _year = e?.year ?? 1;
    _section = e?.section ?? 'A';
    _status = e?.status ?? 'Active';
  }

  @override
  void dispose() {
    _regController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _attendanceController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final attendance = double.tryParse(_attendanceController.text.trim()) ?? 85;
    final cgpa = double.tryParse(_cgpaController.text.trim()) ?? 8.0;
    final result = Student(
      id: widget.existing?.id ?? 'stu-${DateTime.now().microsecondsSinceEpoch}',
      registerNo: _regController.text.trim().toUpperCase(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      department: _department,
      year: _year,
      section: _section,
      attendancePct: attendance.clamp(0, 100),
      cgpa: cgpa.clamp(0, 10),
      status: _status,
      enrolledDate: widget.existing?.enrolledDate ?? DateTime.now(),
      avatarStoragePath: widget.existing?.avatarStoragePath,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        isEdit ? 'Edit Student Record' : 'Add New Student',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _regController,
                  decoration: const InputDecoration(
                    labelText: 'Register Number',
                    hintText: 'e.g. 24CS045',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'College Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _department,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          border: OutlineInputBorder(),
                        ),
                        items: widget.departments
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _department = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: _year,
                        decoration: const InputDecoration(
                          labelText: 'Year',
                          border: OutlineInputBorder(),
                        ),
                        items: const [1, 2, 3, 4]
                            .map(
                              (y) => DropdownMenuItem(
                                value: y,
                                child: Text('Year $y'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _year = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _section,
                        decoration: const InputDecoration(
                          labelText: 'Section',
                          border: OutlineInputBorder(),
                        ),
                        items: const ['A', 'B', 'C']
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text('Sec $s'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _section = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const ['Active', 'At Risk', 'Low Attendance']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _attendanceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Attendance %',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _cgpaController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'CGPA (0 - 10)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
          child: Text(isEdit ? 'Save Changes' : 'Add Student'),
        ),
      ],
    );
  }
}
