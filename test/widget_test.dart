import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_student_hub/app.dart';
import 'package:smart_student_hub/core/models/auth_session.dart';
import 'package:smart_student_hub/core/models/report_filter.dart';
import 'package:smart_student_hub/core/models/user_role.dart';
import 'package:smart_student_hub/core/services/auth_role_service.dart';
import 'package:smart_student_hub/core/services/dashboard_repository.dart';
import 'package:smart_student_hub/core/services/excel_export_service.dart';
import 'package:smart_student_hub/main.dart';

void main() {
  testWidgets('Admin Dashboard renders overview KPIs and sidebar navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Smart Student Hub'), findsOneWidget);
    expect(find.text('Total Students'), findsWidgets);
    expect(find.text('Total Faculty'), findsOneWidget);
    expect(find.text('Total Departments'), findsOneWidget);
    expect(find.text('Overall Attendance'), findsOneWidget);
    expect(find.text('Average CGPA'), findsOneWidget);

    // Navigate to Student Management via sidebar.
    await tester.tap(find.text('Student Management'));
    await tester.pumpAndSettle();
    expect(find.text('Student Directory & Records'), findsOneWidget);
    expect(find.text('Add Student'), findsOneWidget);

    // Navigate to Certificates & Internships via sidebar.
    await tester.tap(find.text('Certificates & Internships'));
    await tester.pumpAndSettle();
    expect(
      find.text('Certificates & Internships Verification'),
      findsOneWidget,
    );
  });

  testWidgets('Admin Dashboard adapts cleanly on mobile layout with drawer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Open Navigation Menu'), findsOneWidget);
    await tester.tap(find.byTooltip('Open Navigation Menu'));
    await tester.pumpAndSettle();

    expect(find.text('Smart Student Hub'), findsOneWidget);
    await tester.tap(find.text('Faculty Management'));
    await tester.pumpAndSettle();
    expect(find.text('Faculty Directory'), findsOneWidget);
  });

  testWidgets('HOD, Tutor, and Student roles are blocked with Access Denied', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    for (final blockedRole in [
      UserRole.hod,
      UserRole.tutor,
      UserRole.student,
    ]) {
      final authService = AuthRoleService(
        initialSession: AuthSession(
          userId: 'u-${blockedRole.dbValue}',
          fullName: 'Test ${blockedRole.displayName}',
          email: '${blockedRole.dbValue}@college.edu',
          role: blockedRole,
          verifiedViaSupabase: true,
        ),
      );

      await tester.pumpWidget(
        SmartStudentHubApp(
          authService: authService,
          repository: DashboardRepository(),
          initialRoute: '/admin',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Access Denied'), findsOneWidget);
    }
  });

  testWidgets(
    'Principal has read-only overview/reports and gets Access Denied on restricted pages',
    (WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authService = AuthRoleService(
      initialSession: const AuthSession(
        userId: 'u-principal',
        fullName: 'Dr. S. Padmanabhan',
        email: 'principal@college.edu',
        role: UserRole.principal,
        verifiedViaSupabase: true,
      ),
    );

    await tester.pumpWidget(
      SmartStudentHubApp(
        authService: authService,
        repository: DashboardRepository(),
        initialRoute: '/admin',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read-Only (Principal)'), findsOneWidget);
    expect(find.text('Total Students'), findsWidgets);

    // Principal can open Reports & Analytics.
    await tester.tap(find.text('Reports & Analytics'));
    await tester.pumpAndSettle();
    expect(
      find.text('College Reports & Excel (.xlsx) Export'),
      findsOneWidget,
    );

    // Principal cannot open Student Management -> shows Access Denied.
    await tester.tap(find.text('Student Management'));
    await tester.pumpAndSettle();
    expect(find.text('Access Denied'), findsOneWidget);
  });

  test('ExcelExportService generates valid filtered .xlsx workbook', () {
    final repo = DashboardRepository();
    const service = ExcelExportService();

    final bytes = service.buildReportBytes(
      repository: repo,
      filter: const ReportFilter(
        department: 'CSE',
        year: 3,
        section: 'A',
        reportType: ReportType.comprehensiveSummary,
      ),
    );

    expect(bytes, isNotEmpty);
    final decoded = Excel.decodeBytes(bytes);
    expect(decoded.tables.keys, contains('College Summary'));
    expect(decoded.tables.keys, contains('Students'));
    expect(decoded.tables.keys, contains('Attendance'));
    expect(decoded.tables.keys, contains('Certificates & Internships'));

    // Header row + matching CSE Year 3 Sec A student (Aarav Sharma 22CS014).
    final studentSheet = decoded.tables['Students']!;
    expect(studentSheet.maxRows, equals(2));
  });
}
