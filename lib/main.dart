import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/history_db.dart';
import 'services/logo_store.dart';
import 'services/settings_service.dart';
import 'state/editor_state.dart';
import 'strings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsService();
  await settings.load();
  final history = HistoryDb();
  await history.open();
  try {
    await LogoStore.cleanupOrphans(history);
  } catch (_) {}
  final editor = EditorState(settings);
  runApp(QrForgeApp(settings: settings, history: history, editor: editor));
}

class QrForgeApp extends StatelessWidget {
  final SettingsService settings;
  final HistoryDb history;
  final EditorState editor;

  const QrForgeApp({
    super.key,
    required this.settings,
    required this.history,
    required this.editor,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: settings.themeMode,
      builder: (context, mode, _) => _app(mode),
    );
  }

  Widget _app(ThemeMode mode) {
    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: settings.onboardingDone
          ? _home()
          : Builder(
              builder: (context) => OnboardingScreen(
                settings: settings,
                onDone: () async {
                  await settings.setOnboardingDone(true);
                  if (!context.mounted) return;
                  Navigator.of(
                    context,
                  ).pushReplacement(MaterialPageRoute(builder: (_) => _home()));
                },
              ),
            ),
    );
  }

  Widget _home() =>
      HomeShell(settings: settings, history: history, editor: editor);
}
