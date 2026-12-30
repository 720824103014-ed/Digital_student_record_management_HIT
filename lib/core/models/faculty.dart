/// College faculty record mapped to the Supabase `faculty` table.
class FacultyMember {
  const FacultyMember({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.department,
    required this.designation,
    required this.phone,
    required this.coursesCount,
    required this.status,
    this.avatarStoragePath,
  });

  final String id;
  final String employeeId;
  final String name;
  final String email;
  final String department;
  final String designation;
  final String phone;
  final int coursesCount;
  final String status;
  final String? avatarStoragePath;

  factory FacultyMember.fromJson(Map<String, dynamic> json) {
    return FacultyMember(
      id: (json['id'] ?? '').toString(),
      employeeId: (json['employee_id'] ?? '').toString(),
      name: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      department: (json['department_code'] ?? '').toString(),
      designation: (json['designation'] ?? 'Assistant Professor').toString(),
      phone: (json['phone'] ?? '').toString(),
      coursesCount: (json['courses_count'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'Active').toString(),
      avatarStoragePath: json['avatar_path']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'full_name': name,
      'email': email,
      'department_code': department,
      'designation': designation,
      'phone': phone,
      'courses_count': coursesCount,
      'status': status,
      'avatar_path': avatarStoragePath,
    };
  }

  FacultyMember copyWith({
    String? id,
    String? employeeId,
    String? name,
    String? email,
    String? department,
    String? designation,
    String? phone,
    int? coursesCount,
    String? status,
    String? avatarStoragePath,
  }) {
    return FacultyMember(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      name: name ?? this.name,
      email: email ?? this.email,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      phone: phone ?? this.phone,
      coursesCount: coursesCount ?? this.coursesCount,
      status: status ?? this.status,
      avatarStoragePath: avatarStoragePath ?? this.avatarStoragePath,
    );
  }
}
