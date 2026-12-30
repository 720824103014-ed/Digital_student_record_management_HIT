import 'package:material_ui/material_ui.dart';

import 'core/constants/app_colors.dart';
import 'core/models/user_role.dart';
import 'core/services/auth_role_service.dart';
import 'core/services/dashboard_repository.dart';
import 'core/services/excel_export_service.dart';
import 'features/admin/admin_dashboard_shell.dart';
import 'features/auth/access_denied_screen.dart';
import 'features/auth/login_placeholder_screen.dart';
import 'features/auth/role_dashboard_placeholder_screen.dart';

/// Root Smart Student Hub application configured with guarded role routes
/// ready for future Login, HOD, Tutor, and Student dashboard integration.
class SmartStudentHubApp extends StatefulWidget {
  const SmartStudentHubApp({
    super.key,
    this.authService,
    this.repository,
    this.exportService = const ExcelExportService(),
    this.initialRoute = '/admin',
  });

  final AuthRoleService? authService;
  final DashboardRepository? repository;
  final ExcelExportService exportService;
  final String initialRoute;

  @override
  State<SmartStudentHubApp> createState() => _SmartStudentHubAppState();
}

class _SmartStudentHubAppState extends State<SmartStudentHubApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final AuthRoleService _authService;
  late final DashboardRepository _repository;
  late final bool _ownsServices;

  @override
  void initState() {
    super.initState();
    _ownsServices = widget.authService == null || widget.repository == null;
    _authService = widget.authService ?? AuthRoleService();
    _repository = widget.repository ?? DashboardRepository();
    _repository.syncFromSupabase();
  }

  @override
  void dispose() {
    if (_ownsServices) {
      _authService.dispose();
      _repository.dispose();
    }
    super.dispose();
  }

  Future<void> _handleLogout() async {
    await _authService.signOut();
    _navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
  }

  void _navigateToRoleHome(UserRole role) {
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      role.homeRoute,
      (_) => false,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/admin';

    Widget page;
    switch (name) {
      case '/login':
        page = LoginPlaceholderScreen(
          authService: _authService,
          onAuthenticated: _navigateToRoleHome,
        );
        break;
      case '/hod':
      case '/tutor':
      case '/student':
        final session = _authService.currentSession;
        if (session == null) {
          page = LoginPlaceholderScreen(
            authService: _authService,
            onAuthenticated: _navigateToRoleHome,
          );
        } else {
          page = RoleDashboardPlaceholderScreen(
            session: session,
            onTryOpenAdmin: () =>
                _navigatorKey.currentState?.pushNamed('/admin'),
            onLogout: _handleLogout,
          );
        }
        break;
      case '/access-denied':
        final role = _authService.currentRole ?? UserRole.student;
        page = AccessDeniedScreen(
          verifiedRole: role,
          attemptedPageTitle: 'Admin Dashboard',
          onReturnHome: () => _navigateToRoleHome(role),
          onLogout: _handleLogout,
        );
        break;
      case '/':
      case '/admin':
      default:
        final session = _authService.currentSession;
        if (session == null) {
          page = LoginPlaceholderScreen(
            authService: _authService,
            onAuthenticated: _navigateToRoleHome,
          );
        } else if (!session.role.canOpenAdminDashboard) {
          page = AccessDeniedScreen(
            verifiedRole: session.role,
            attemptedPageTitle: 'Admin Dashboard',
            onReturnHome: () => _navigateToRoleHome(session.role),
            onLogout: _handleLogout,
          );
        } else {
          page = AdminDashboardShell(
            authService: _authService,
            repository: _repository,
            onLogout: _handleLogout,
            onNavigateToRoleHome: _navigateToRoleHome,
            exportService: widget.exportService,
          );
        }
        break;
    }

    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Smart Student Hub - Admin Dashboard',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.cardBg,
        ),
        scaffoldBackgroundColor: AppColors.canvasBg,
        cardTheme: CardThemeData(
          color: AppColors.cardBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      initialRoute: widget.initialRoute,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
