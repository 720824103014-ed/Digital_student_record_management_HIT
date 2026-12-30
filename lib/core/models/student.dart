/// College student record mapped to the Supabase `students` table.
class Student {
  const Student({
    required this.id,
    required this.registerNo,
    required this.name,
    required this.email,
    required this.department,
    required this.year,
    required this.section,
    required this.attendancePct,
    required this.cgpa,
    required this.status,
    required this.enrolledDate,
    this.avatarStoragePath,
  });

  final String id;
  final String registerNo;
  final String name;
  final String email;
  final String department;
  final int year;
  final String section;
  final double attendancePct;
  final double cgpa;
  final String status;
  final DateTime enrolledDate;
  final String? avatarStoragePath;

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: (json['id'] ?? '').toString(),
      registerNo: (json['register_no'] ?? '').toString(),
      name: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      department: (json['department_code'] ?? '').toString(),
      year: (json['year_of_study'] as num?)?.toInt() ?? 1,
      section: (json['section'] ?? 'A').toString(),
      attendancePct: (json['attendance_pct'] as num?)?.toDouble() ?? 0.0,
      cgpa: (json['cgpa'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] ?? 'Active').toString(),
      enrolledDate:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime(2024, 8, 1),
      avatarStoragePath: json['avatar_path']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'register_no': registerNo,
      'full_name': name,
      'email': email,
      'department_code': department,
      'year_of_study': year,
      'section': section,
      'attendance_pct': attendancePct,
      'cgpa': cgpa,
      'status': status,
      'avatar_path': avatarStoragePath,
    };
  }

  Student copyWith({
    String? id,
    String? registerNo,
    String? name,
    String? email,
    String? department,
    int? year,
    String? section,
    double? attendancePct,
    double? cgpa,
    String? status,
    DateTime? enrolledDate,
    String? avatarStoragePath,
  }) {
    return Student(
      id: id ?? this.id,
      registerNo: registerNo ?? this.registerNo,
      name: name ?? this.name,
      email: email ?? this.email,
      department: department ?? this.department,
      year: year ?? this.year,
      section: section ?? this.section,
      attendancePct: attendancePct ?? this.attendancePct,
      cgpa: cgpa ?? this.cgpa,
      status: status ?? this.status,
      enrolledDate: enrolledDate ?? this.enrolledDate,
      avatarStoragePath: avatarStoragePath ?? this.avatarStoragePath,
    );
  }
}
