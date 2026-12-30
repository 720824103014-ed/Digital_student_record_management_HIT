import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/user_role.dart';
import '../../core/services/auth_role_service.dart';

/// Placeholder login screen prepared for future integration with Supabase Auth.
///
/// When Supabase is configured, role verification queries `public.profiles`
/// after sign-in—ignoring any client-side role dropdown. When running without
/// credentials, users can preview how each role behaves under access control.
class LoginPlaceholderScreen extends StatefulWidget {
  const LoginPlaceholderScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  final AuthRoleService authService;
  final void Function(UserRole role) onAuthenticated;

  @override
  State<LoginPlaceholderScreen> createState() => _LoginPlaceholderScreenState();
}

class _LoginPlaceholderScreenState extends State<LoginPlaceholderScreen> {
  final _emailController = TextEditingController(
    text: 'admin@smartstudenthub.edu',
  );
  final _passwordController = TextEditingController(text: '••••••••');
  UserRole _demoSelectedRole = UserRole.admin;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final success = await widget.authService.signIn(
      email: _emailController.text,
      password: _passwordController.text,
      demoRoleFallback: _demoSelectedRole,
    );
    if (!mounted) return;
    if (success && widget.authService.currentRole != null) {
      widget.onAuthenticated(widget.authService.currentRole!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = widget.authService.isLiveSupabase;
    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 30,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: AppColors.primary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Smart Student Hub',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'College Portal Sign In (Integration Ready)',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isLive
                          ? AppColors.successBg
                          : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isLive
                          ? 'Supabase Connected: Role is verified from PostgreSQL `profiles` after sign-in.'
                          : 'Sample Data Mode: Choose a role below to test Admin, Principal (read-only), or HOD/Tutor/Student access blocks.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isLive
                            ? AppColors.success
                            : AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'College Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (!isLive) ...[
                    const SizedBox(height: 14),
                    DropdownButtonFormField<UserRole>(
                      isExpanded: true,
                      initialValue: _demoSelectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Demo Role Preview (Sample Mode Only)',
                        prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: UserRole.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _demoSelectedRole = value);
                        }
                      },
                    ),
                  ],
                  if (widget.authService.authError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.authService.authError!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: widget.authService.isCheckingRole
                        ? null
                        : _handleLogin,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: AppColors.primary,
                    ),
                    child: widget.authService.isCheckingRole
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Sign In & Verify Role'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
