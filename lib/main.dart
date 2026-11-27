import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'services/history_db.dart';
import 'services/logo_store.dart';
import 'services/settings_service.dart';
import 'state/editor_state.dart';
import 'strings.dart';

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
  runApp(QrAtolyeApp(settings: settings, history: history, editor: editor));
}

class QrAtolyeApp extends StatelessWidget {
  final SettingsService settings;
  final HistoryDb history;
  final EditorState editor;

  const QrAtolyeApp({
    super.key,
    required this.settings,
    required this.history,
    required this.editor,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeShell(settings: settings, history: history, editor: editor),
    );
  }
}
