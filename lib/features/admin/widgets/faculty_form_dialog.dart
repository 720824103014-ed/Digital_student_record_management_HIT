import 'package:material_ui/material_ui.dart';

import '../../../core/models/faculty.dart';

/// Modal dialog to add or edit a college faculty member.
class FacultyFormDialog extends StatefulWidget {
  const FacultyFormDialog({
    super.key,
    required this.departments,
    this.existing,
  });

  final List<String> departments;
  final FacultyMember? existing;

  @override
  State<FacultyFormDialog> createState() => _FacultyFormDialogState();
}

class _FacultyFormDialogState extends State<FacultyFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _empIdController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _designationController;
  late final TextEditingController _phoneController;
  late final TextEditingController _coursesController;

  late String _department;
  late String _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _empIdController = TextEditingController(text: e?.employeeId ?? '');
    _nameController = TextEditingController(text: e?.name ?? '');
    _emailController = TextEditingController(text: e?.email ?? '');
    _designationController = TextEditingController(
      text: e?.designation ?? 'Assistant Professor',
    );
    _phoneController = TextEditingController(
      text: e?.phone ?? '+91 98400 00000',
    );
    _coursesController = TextEditingController(
      text: (e?.coursesCount ?? 4).toString(),
    );
    _department = e?.department ?? widget.departments.first;
    _status = e?.status ?? 'Active';
  }

  @override
  void dispose() {
    _empIdController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    _phoneController.dispose();
    _coursesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final member = FacultyMember(
      id: widget.existing?.id ?? 'fac-${DateTime.now().microsecondsSinceEpoch}',
      employeeId: _empIdController.text.trim().toUpperCase(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      department: _department,
      designation: _designationController.text.trim(),
      phone: _phoneController.text.trim(),
      coursesCount: int.tryParse(_coursesController.text.trim()) ?? 3,
      status: _status,
    );
    Navigator.of(context).pop(member);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        isEdit ? 'Edit Faculty Member' : 'Add Faculty Member',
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
                  controller: _empIdController,
                  decoration: const InputDecoration(
                    labelText: 'Employee ID',
                    hintText: 'e.g. FAC-150',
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
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const ['Active', 'On Leave']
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
                TextFormField(
                  controller: _designationController,
                  decoration: const InputDecoration(
                    labelText: 'Designation',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _coursesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Courses',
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
          child: Text(isEdit ? 'Save Changes' : 'Add Faculty'),
        ),
      ],
    );
  }
}
