/// Monthly attendance and academic performance chart data point.
class MonthlyPerformancePoint {
  const MonthlyPerformancePoint({
    required this.monthLabel,
    required this.attendancePct,
    required this.averageGpa,
  });

  final String monthLabel;
  final double attendancePct;
  final double averageGpa;
}

/// Daily or session attendance record used in Attendance Monitoring & Excel reports.
class AttendanceLogItem {
  const AttendanceLogItem({
    required this.id,
    required this.registerNo,
    required this.studentName,
    required this.department,
    required this.year,
    required this.section,
    required this.date,
    required this.classesAttended,
    required this.totalClasses,
    required this.status,
  });

  final String id;
  final String registerNo;
  final String studentName;
  final String department;
  final int year;
  final String section;
  final DateTime date;
  final int classesAttended;
  final int totalClasses;
  final String status;

  double get percentage =>
      totalClasses == 0 ? 0 : (classesAttended / totalClasses) * 100.0;
}
