import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.instance.initializeIfConfigured();
  runApp(const MyApp());
}

/// Application root preserving `MyApp` as the entry point in `lib/main.dart`.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const SmartStudentHubApp();
  }
}
