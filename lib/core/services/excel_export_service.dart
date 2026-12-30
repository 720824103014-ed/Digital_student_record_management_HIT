import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import '../models/attendance_record.dart';
import '../models/certificate_record.dart';
import '../models/department.dart';
import '../models/report_filter.dart';
import '../models/student.dart';
import 'dashboard_repository.dart';
import 'export_saver.dart';

/// Output metadata from generating and exporting an `.xlsx` workbook.
class ExcelExportResult {
  const ExcelExportResult({
    required this.fileName,
    required this.bytes,
    required this.exportedRowCount,
    this.savedPath,
  });

  final String fileName;
  final Uint8List bytes;
  final int exportedRowCount;
  final String? savedPath;
}

/// Builds and exports multi-sheet `.xlsx` reports for the Admin Dashboard.
class ExcelExportService {
  const ExcelExportService();

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  /// Generates an `.xlsx` workbook in memory for the supplied [filter].
  Uint8List buildReportBytes({
    required DashboardRepository repository,
    required ReportFilter filter,
  }) {
    final excel = Excel.createExcel();
    const summarySheetName = 'College Summary';
    excel.rename('Sheet1', summarySheetName);

    final students = repository.filterStudents(filter);
    final attendance = repository.filterAttendanceLogs(filter);
    final certificates = repository.filterCertificates(filter);
    final departments = filter.department == 'All'
        ? repository.departments
        : repository.departments
              .where((d) => d.code == filter.department)
              .toList();

    _populateSummarySheet(
      sheet: excel[summarySheetName],
      repository: repository,
      filter: filter,
      departments: departments,
    );

    if (filter.reportType == ReportType.comprehensiveSummary ||
        filter.reportType == ReportType.studentPerformance) {
      _populateStudentsSheet(excel['Students'], students);
    }

    if (filter.reportType == ReportType.comprehensiveSummary ||
        filter.reportType == ReportType.attendanceSummary) {
      _populateAttendanceSheet(excel['Attendance'], attendance);
    }

    if (filter.reportType == ReportType.comprehensiveSummary ||
        filter.reportType == ReportType.certificatesInternships) {
      _populateCertificatesSheet(
        excel['Certificates & Internships'],
        certificates,
      );
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to encode Excel workbook.');
    }
    return Uint8List.fromList(encoded);
  }

  /// Generates the `.xlsx` file and saves/shares it on the current platform.
  Future<ExcelExportResult> exportReport({
    required DashboardRepository repository,
    required ReportFilter filter,
  }) async {
    final bytes = buildReportBytes(repository: repository, filter: filter);
    final dateStamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final deptSuffix = filter.department == 'All' ? 'ALL' : filter.department;
    final fileName = 'smart_student_hub_${deptSuffix}_$dateStamp.xlsx';

    final savedPath = await saveAndShareExcelBytes(
      bytes: bytes,
      fileName: fileName,
    );

    final totalRows = switch (filter.reportType) {
      ReportType.comprehensiveSummary =>
        repository.filterStudents(filter).length +
            repository.filterAttendanceLogs(filter).length +
            repository.filterCertificates(filter).length,
      ReportType.studentPerformance => repository.filterStudents(filter).length,
      ReportType.attendanceSummary =>
        repository.filterAttendanceLogs(filter).length,
      ReportType.certificatesInternships =>
        repository.filterCertificates(filter).length,
    };

    return ExcelExportResult(
      fileName: fileName,
      bytes: bytes,
      exportedRowCount: totalRows,
      savedPath: savedPath,
    );
  }

  CellStyle get _headerStyle => CellStyle(
    bold: true,
    fontSize: 11,
    fontColorHex: ExcelColor.white,
    backgroundColorHex: ExcelColor.fromHexString('FF0F172A'),
    horizontalAlign: HorizontalAlign.Left,
    verticalAlign: VerticalAlign.Center,
  );

  CellStyle get _sectionStyle => CellStyle(
    bold: true,
    fontSize: 13,
    fontColorHex: ExcelColor.fromHexString('FF1D4ED8'),
  );

  void _populateSummarySheet({
    required Sheet sheet,
    required DashboardRepository repository,
    required ReportFilter filter,
    required List<DepartmentInfo> departments,
  }) {
    final titleCell = sheet.cell(CellIndex.indexByString('A1'));
    titleCell.value = TextCellValue(
      'Smart Student Hub - ${filter.reportType.label}',
    );
    titleCell.cellStyle = _sectionStyle;

    sheet.cell(CellIndex.indexByString('A2')).value = TextCellValue(
      'Generated: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
    );
    sheet.cell(CellIndex.indexByString('A3')).value = TextCellValue(
      'Filters -> Department: ${filter.department}, Year: ${filter.year?.toString() ?? "All"}, Section: ${filter.section}, '
      'Date Range: ${filter.startDate != null ? _dateFormat.format(filter.startDate!) : "Any"} to '
      '${filter.endDate != null ? _dateFormat.format(filter.endDate!) : "Any"}',
    );

    final kpiHeaders = ['Metric', 'Value'];
    _writeHeaderRow(sheet, 4, kpiHeaders);

    final kpiRows = <(String, String)>[
      ('Institution', repository.institutionName),
      ('Academic Year', repository.academicYear),
      ('Total Students', repository.totalStudents.toString()),
      ('Total Faculty', repository.totalFaculty.toString()),
      ('Total Departments', repository.totalDepartments.toString()),
      (
        'Overall Attendance %',
        '${repository.overallAttendancePct.toStringAsFixed(1)}%',
      ),
      ('Average CGPA', repository.averageCgpa.toStringAsFixed(2)),
      (
        'Pending Document Verifications',
        repository.pendingVerificationsCount.toString(),
      ),
      ('Active Internships', repository.activeInternshipsCount.toString()),
    ];

    for (var i = 0; i < kpiRows.length; i++) {
      final r = 5 + i;
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r))
          .value = TextCellValue(kpiRows[i].$1);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
          .value = TextCellValue(kpiRows[i].$2);
    }

    const deptStartRow = 16;
    _writeHeaderRow(sheet, deptStartRow, [
      'Dept Code',
      'Department Name',
      'HOD',
      'Students',
      'Faculty',
      'Avg Attendance %',
      'Avg CGPA',
      'Active Internships',
    ]);

    for (var i = 0; i < departments.length; i++) {
      final d = departments[i];
      final row = deptStartRow + 1 + i;
      _writeRowValues(sheet, row, [
        TextCellValue(d.code),
        TextCellValue(d.name),
        TextCellValue(d.hodName),
        IntCellValue(d.totalStudents),
        IntCellValue(d.totalFaculty),
        DoubleCellValue(double.parse(d.avgAttendancePct.toStringAsFixed(1))),
        DoubleCellValue(double.parse(d.avgCgpa.toStringAsFixed(2))),
        IntCellValue(d.activeInternships),
      ]);
    }
  }

  void _populateStudentsSheet(Sheet sheet, List<Student> students) {
    _writeHeaderRow(sheet, 0, [
      'Register No',
      'Student Name',
      'Email',
      'Department',
      'Year',
      'Section',
      'Attendance %',
      'CGPA',
      'Status',
      'Enrolled Date',
    ]);

    for (var i = 0; i < students.length; i++) {
      final s = students[i];
      _writeRowValues(sheet, i + 1, [
        TextCellValue(s.registerNo),
        TextCellValue(s.name),
        TextCellValue(s.email),
        TextCellValue(s.department),
        IntCellValue(s.year),
        TextCellValue(s.section),
        DoubleCellValue(double.parse(s.attendancePct.toStringAsFixed(1))),
        DoubleCellValue(double.parse(s.cgpa.toStringAsFixed(2))),
        TextCellValue(s.status),
        TextCellValue(_dateFormat.format(s.enrolledDate)),
      ]);
    }
  }

  void _populateAttendanceSheet(Sheet sheet, List<AttendanceLogItem> logs) {
    _writeHeaderRow(sheet, 0, [
      'Register No',
      'Student Name',
      'Department',
      'Year',
      'Section',
      'Date',
      'Attended',
      'Total Classes',
      'Percentage %',
      'Status',
    ]);

    for (var i = 0; i < logs.length; i++) {
      final log = logs[i];
      _writeRowValues(sheet, i + 1, [
        TextCellValue(log.registerNo),
        TextCellValue(log.studentName),
        TextCellValue(log.department),
        IntCellValue(log.year),
        TextCellValue(log.section),
        TextCellValue(_dateFormat.format(log.date)),
        IntCellValue(log.classesAttended),
        IntCellValue(log.totalClasses),
        DoubleCellValue(double.parse(log.percentage.toStringAsFixed(1))),
        TextCellValue(log.status),
      ]);
    }
  }

  void _populateCertificatesSheet(
    Sheet sheet,
    List<CertificateRecord> records,
  ) {
    _writeHeaderRow(sheet, 0, [
      'Register No',
      'Student Name',
      'Department',
      'Year',
      'Section',
      'Title',
      'Category',
      'Issuer',
      'Submitted Date',
      'Status',
      'Storage Path',
      'Remarks',
    ]);

    for (var i = 0; i < records.length; i++) {
      final c = records[i];
      _writeRowValues(sheet, i + 1, [
        TextCellValue(c.studentRegisterNo),
        TextCellValue(c.studentName),
        TextCellValue(c.department),
        IntCellValue(c.year),
        TextCellValue(c.section),
        TextCellValue(c.title),
        TextCellValue(c.category.name.toUpperCase()),
        TextCellValue(c.issuer),
        TextCellValue(_dateFormat.format(c.submittedDate)),
        TextCellValue(c.status.name.toUpperCase()),
        TextCellValue('${c.storageBucket}/${c.storagePath}'),
        TextCellValue(c.remarks ?? '-'),
      ]);
    }
  }

  void _writeHeaderRow(Sheet sheet, int rowIndex, List<String> headers) {
    for (var col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
      );
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = _headerStyle;
      sheet.setColumnWidth(col, 18);
    }
  }

  void _writeRowValues(Sheet sheet, int rowIndex, List<CellValue> values) {
    for (var col = 0; col < values.length; col++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex))
          .value = values[col];
    }
  }
}
