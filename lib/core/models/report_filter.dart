/// Types of college-wide Excel reports available for export.
enum ReportType {
  comprehensiveSummary('Comprehensive College Report'),
  studentPerformance('Student Roster & Academic Report'),
  attendanceSummary('Attendance Monitoring Report'),
  certificatesInternships('Certificates & Internships Report');

  const ReportType(this.label);

  final String label;
}

/// Filter parameters applied to report previews and `.xlsx` exports.
class ReportFilter {
  const ReportFilter({
    this.department = 'All',
    this.year,
    this.section = 'All',
    this.startDate,
    this.endDate,
    this.reportType = ReportType.comprehensiveSummary,
  });

  final String department;
  final int? year;
  final String section;
  final DateTime? startDate;
  final DateTime? endDate;
  final ReportType reportType;

  ReportFilter copyWith({
    String? department,
    int? year,
    bool clearYear = false,
    String? section,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? endDate,
    bool clearEndDate = false,
    ReportType? reportType,
  }) {
    return ReportFilter(
      department: department ?? this.department,
      year: clearYear ? null : (year ?? this.year),
      section: section ?? this.section,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      reportType: reportType ?? this.reportType,
    );
  }
}
