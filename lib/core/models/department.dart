/// College department summary mapped to the Supabase `departments` table.
class DepartmentInfo {
  const DepartmentInfo({
    required this.id,
    required this.code,
    required this.name,
    required this.hodName,
    required this.totalStudents,
    required this.totalFaculty,
    required this.avgAttendancePct,
    required this.avgCgpa,
    required this.activeInternships,
  });

  final String id;
  final String code;
  final String name;
  final String hodName;
  final int totalStudents;
  final int totalFaculty;
  final double avgAttendancePct;
  final double avgCgpa;
  final int activeInternships;

  factory DepartmentInfo.fromJson(Map<String, dynamic> json) {
    return DepartmentInfo(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      hodName: (json['hod_name'] ?? 'Unassigned').toString(),
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      totalFaculty: (json['total_faculty'] as num?)?.toInt() ?? 0,
      avgAttendancePct: (json['avg_attendance_pct'] as num?)?.toDouble() ?? 0.0,
      avgCgpa: (json['avg_cgpa'] as num?)?.toDouble() ?? 0.0,
      activeInternships: (json['active_internships'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'hod_name': hodName,
    };
  }

  DepartmentInfo copyWith({
    String? id,
    String? code,
    String? name,
    String? hodName,
    int? totalStudents,
    int? totalFaculty,
    double? avgAttendancePct,
    double? avgCgpa,
    int? activeInternships,
  }) {
    return DepartmentInfo(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      hodName: hodName ?? this.hodName,
      totalStudents: totalStudents ?? this.totalStudents,
      totalFaculty: totalFaculty ?? this.totalFaculty,
      avgAttendancePct: avgAttendancePct ?? this.avgAttendancePct,
      avgCgpa: avgCgpa ?? this.avgCgpa,
      activeInternships: activeInternships ?? this.activeInternships,
    );
  }
}
