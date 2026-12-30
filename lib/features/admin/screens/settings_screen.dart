import 'package:material_ui/material_ui.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/dashboard_repository.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

/// College administration settings & Supabase PostgreSQL/Storage connection info.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    required this.isReadOnly,
  });

  final DashboardRepository repository;
  final bool isReadOnly;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _institutionController;
  late final TextEditingController _academicYearController;
  late double _threshold;
  late bool _emailAlerts;
  late bool _autoVerify;

  @override
  void initState() {
    super.initState();
    _institutionController = TextEditingController(
      text: widget.repository.institutionName,
    );
    _academicYearController = TextEditingController(
      text: widget.repository.academicYear,
    );
    _threshold = widget.repository.attendanceAlertThreshold;
    _emailAlerts = widget.repository.emailAlertsEnabled;
    _autoVerify = widget.repository.autoVerifyInternships;
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  void _save() {
    widget.repository.updateSettings(
      institutionName: _institutionController.text.trim(),
      academicYear: _academicYearController.text.trim(),
      attendanceAlertThreshold: _threshold,
      emailAlertsEnabled: _emailAlerts,
      autoVerifyInternships: _autoVerify,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dashboard settings saved.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = SupabaseService.instance.isLiveConnected;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionCard(
            title: 'Supabase Backend & Storage Status',
            subtitle:
                'Configure `SUPABASE_URL` and `SUPABASE_ANON_KEY` in lib/core/config/supabase_config.dart',
            trailing: StatusBadge(
              label: isConnected ? 'Connected' : 'Sample Data Mode',
              color: isConnected ? AppColors.success : AppColors.primaryDark,
              backgroundColor: isConnected
                  ? AppColors.successBg
                  : AppColors.primaryLight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoTile(
                  'PostgreSQL Tables Expected',
                  'departments, profiles, students, faculty, attendance_records, academic_records, certificates_internships, notifications',
                ),
                const SizedBox(height: 8),
                _infoTile(
                  'Supabase Storage Buckets',
                  '${SupabaseConfig.avatarsBucket} (profile photos), ${SupabaseConfig.certificatesBucket} (student PDF & image documents)',
                ),
                const SizedBox(height: 8),
                _infoTile(
                  'SQL Schema Script',
                  'Run supabase/schema.sql inside your Supabase SQL Editor to create tables, RLS policies, and storage buckets.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Institution & Academic Preferences',
            subtitle: 'Control global college thresholds and notifications',
            trailing: widget.isReadOnly
                ? null
                : FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text('Save Settings'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _institutionController,
                  enabled: !widget.isReadOnly,
                  decoration: const InputDecoration(
                    labelText: 'Institution Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _academicYearController,
                  enabled: !widget.isReadOnly,
                  decoration: const InputDecoration(
                    labelText: 'Active Academic Year / Semester',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Low Attendance Alert Threshold: ${_threshold.toInt()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Slider(
                  value: _threshold,
                  min: 60,
                  max: 90,
                  divisions: 6,
                  label: '${_threshold.toInt()}%',
                  onChanged: widget.isReadOnly
                      ? null
                      : (v) => setState(() => _threshold = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Send attendance & verification alerts'),
                  value: _emailAlerts,
                  onChanged: widget.isReadOnly
                      ? null
                      : (v) => setState(() => _emailAlerts = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Require Admin + HOD dual approval for internships',
                  ),
                  value: !_autoVerify,
                  onChanged: widget.isReadOnly
                      ? null
                      : (v) => setState(() => _autoVerify = !v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String title, String detail) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detail,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
