import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/report_filter.dart';
import '../../core/models/user_role.dart';
import '../../core/services/auth_role_service.dart';
import '../../core/services/dashboard_repository.dart';
import '../../core/services/excel_export_service.dart';
import '../../core/widgets/access_guard.dart';
import 'screens/academic_performance_screen.dart';
import 'screens/attendance_screen.dart';
import 'screens/certificates_screen.dart';
import 'screens/departments_screen.dart';
import 'screens/faculty_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/students_screen.dart';
import 'screens/user_management_screen.dart';
import 'widgets/admin_sidebar.dart';
import 'widgets/admin_top_bar.dart';
import 'widgets/global_search_dialog.dart';
import 'widgets/notifications_drawer.dart';

/// Responsive desktop/mobile shell for the Smart Student Hub Admin Dashboard.
class AdminDashboardShell extends StatefulWidget {
  const AdminDashboardShell({
    super.key,
    required this.authService,
    required this.repository,
    required this.onLogout,
    required this.onNavigateToRoleHome,
    this.initialModule = AdminModule.overview,
    this.exportService = const ExcelExportService(),
  });

  final AuthRoleService authService;
  final DashboardRepository repository;
  final VoidCallback onLogout;
  final void Function(UserRole role) onNavigateToRoleHome;
  final AdminModule initialModule;
  final ExcelExportService exportService;

  @override
  State<AdminDashboardShell> createState() => _AdminDashboardShellState();
}

class _AdminDashboardShellState extends State<AdminDashboardShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AdminModule _selectedModule;
  String _studentSearchPrefill = '';
  String _facultySearchPrefill = '';

  @override
  void initState() {
    super.initState();
    _selectedModule = widget.initialModule;
  }

  Future<void> _exportWithFilter(ReportFilter filter) async {
    try {
      final result = await widget.exportService.exportReport(
        repository: widget.repository,
        filter: filter,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Excel report "${result.fileName}" generated (${result.exportedRowCount} rows).',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not export report: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _openSearchDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => GlobalSearchDialog(
        repository: widget.repository,
        onNavigateModule: (module, query) {
          setState(() {
            _selectedModule = module;
            if (module == AdminModule.students) {
              _studentSearchPrefill = query;
            } else if (module == AdminModule.faculty) {
              _facultySearchPrefill = query;
            }
          });
        },
      ),
    );
  }

  void _openNotificationsDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => NotificationsDialog(
        repository: widget.repository,
        onNavigateModule: (module) => setState(() => _selectedModule = module),
      ),
    );
  }

  Widget _buildModuleBody(bool isReadOnly) {
    switch (_selectedModule) {
      case AdminModule.overview:
        return OverviewScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
          onNavigateModule: (m) => setState(() => _selectedModule = m),
          onQuickExportReport: () => _exportWithFilter(const ReportFilter()),
        );
      case AdminModule.students:
        return StudentsScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
          initialSearchQuery: _studentSearchPrefill,
          onExportFilteredStudents: _exportWithFilter,
        );
      case AdminModule.faculty:
        return FacultyScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
          initialSearchQuery: _facultySearchPrefill,
        );
      case AdminModule.departments:
        return DepartmentsScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
        );
      case AdminModule.attendance:
        return AttendanceScreen(
          repository: widget.repository,
          onExportAttendance: _exportWithFilter,
        );
      case AdminModule.academics:
        return AcademicPerformanceScreen(repository: widget.repository);
      case AdminModule.certificates:
        return CertificatesScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
        );
      case AdminModule.users:
        return UserManagementScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
        );
      case AdminModule.reports:
        return ReportsScreen(
          repository: widget.repository,
          exportService: widget.exportService,
        );
      case AdminModule.settings:
        return SettingsScreen(
          repository: widget.repository,
          isReadOnly: isReadOnly,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.authService, widget.repository]),
      builder: (context, _) {
        final session = widget.authService.currentSession;
        if (session == null) {
          return const SizedBox.shrink();
        }

        final isCompact = MediaQuery.sizeOf(context).width < 1024;
        final isReadOnly = session.role.isReadOnlyPrincipal;

        return AdminAccessGuard(
          authService: widget.authService,
          attemptedModule: _selectedModule,
          onUnauthenticated: const SizedBox.shrink(),
          onNavigateToRoleHome: (role) {
            if (role.canOpenAdminDashboard) {
              setState(() => _selectedModule = AdminModule.overview);
            } else {
              widget.onNavigateToRoleHome(role);
            }
          },
          onLogout: widget.onLogout,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: AppColors.canvasBg,
            drawer: isCompact
                ? Drawer(
                    backgroundColor: AppColors.sidebarBg,
                    child: AdminSidebar(
                      selectedModule: _selectedModule,
                      currentRole: session.role,
                      pendingVerificationsCount:
                          widget.repository.pendingVerificationsCount,
                      onSelectModule: (module) =>
                          setState(() => _selectedModule = module),
                      onLogout: widget.onLogout,
                      isDrawer: true,
                    ),
                  )
                : null,
            body: Row(
              children: [
                if (!isCompact)
                  AdminSidebar(
                    selectedModule: _selectedModule,
                    currentRole: session.role,
                    pendingVerificationsCount:
                        widget.repository.pendingVerificationsCount,
                    onSelectModule: (module) =>
                        setState(() => _selectedModule = module),
                    onLogout: widget.onLogout,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      AdminTopBar(
                        currentModule: _selectedModule,
                        session: session,
                        unreadNotificationsCount:
                            widget.repository.unreadNotificationsCount,
                        isCompact: isCompact,
                        isLiveSupabase: widget.authService.isLiveSupabase,
                        onOpenDrawer: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                        onOpenSearch: _openSearchDialog,
                        onOpenNotifications: _openNotificationsDialog,
                        onDownloadReport: () =>
                            _exportWithFilter(const ReportFilter()),
                        onSwitchDemoRole: (role) {
                          widget.authService.switchDemoRole(role);
                          if (role == UserRole.principal &&
                              !role.canAccessModule(_selectedModule)) {
                            setState(
                              () => _selectedModule = AdminModule.overview,
                            );
                          }
                        },
                        onLogout: widget.onLogout,
                      ),
                      Expanded(child: _buildModuleBody(isReadOnly)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
