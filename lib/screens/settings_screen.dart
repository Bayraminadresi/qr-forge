import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/app_share.dart';
import '../services/history_db.dart';
import '../services/logo_store.dart';
import '../services/settings_service.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsService settings;
  final EditorState editor;
  final HistoryDb history;

  /// Called after the UI language changes so the whole shell rebuilds.
  final VoidCallback onLanguageChanged;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.editor,
    required this.history,
    required this.onLanguageChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsService get settings => widget.settings;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _deleteHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.delete_forever_outlined),
        title: Text(S.deleteHistory),
        content: Text(S.clearAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.history.deleteAll();
    await LogoStore.cleanupOrphans(
      widget.history,
      keepPath: widget.editor.logoPath,
    );
    _snack(S.historyCleared);
  }

  Future<void> _shareApp() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.link),
              title: Text(S.shareAppLink),
              subtitle: Text(S.shareAppLinkSub),
              onTap: () => Navigator.pop(context, 'link'),
            ),
            ListTile(
              leading: Icon(Icons.android),
              title: Text(S.shareAppApk),
              subtitle: Text(S.shareAppApkSub),
              onTap: () => Navigator.pop(context, 'apk'),
            ),
            SizedBox(height: 8),
          ],
        ),
      ),
    );
    try {
      if (choice == 'link') await AppShare.shareLink();
      if (choice == 'apk') await AppShare.shareApk();
    } catch (_) {
      _snack(S.shareFailed);
    }
  }

  Widget _header(String text) => Padding(
    padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.tabSettings)),
      body: ListView(
        children: [
          _header(S.sectionHistory),
          SwitchListTile(
            secondary: Icon(Icons.history),
            title: Text(S.keepHistory),
            subtitle: Text(S.keepHistorySub),
            value: settings.historyEnabled,
            onChanged: (v) async {
              await settings.setHistoryEnabled(v);
              setState(() {});
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined),
            title: Text(S.deleteHistory),
            onTap: _deleteHistory,
          ),
          Divider(),
          _header(S.sectionApp),
          ListTile(
            leading: Icon(Icons.translate),
            title: Text(S.language),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 8),
              child: SegmentedButton<AppLang>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: AppLang.en, label: Text(S.langEnglish)),
                  ButtonSegment(value: AppLang.tr, label: Text(S.langTurkish)),
                ],
                selected: {S.lang},
                onSelectionChanged: (v) async {
                  await settings.setLanguage(v.first);
                  widget.onLanguageChanged();
                },
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.dark_mode_outlined),
            title: Text(S.theme),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 8),
              child: ValueListenableBuilder<ThemeMode>(
                valueListenable: settings.themeMode,
                builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(S.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(S.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(S.themeDark),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (v) => settings.setThemeMode(v.first),
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.share_outlined),
            title: Text(S.shareApp),
            subtitle: Text(S.shareAppSub),
            onTap: _shareApp,
          ),
          ListTile(
            leading: Icon(Icons.tour_outlined),
            title: Text(S.showTour),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OnboardingScreen(
                    settings: settings,
                    onDone: () => Navigator.of(context).pop(),
                  ),
                ),
              );
              // The tour may have switched the language.
              widget.onLanguageChanged();
            },
          ),
          Divider(),
          _header(S.sectionAbout),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(S.version),
            subtitle: Text(S.appVersion),
          ),
          ListTile(
            leading: Icon(Icons.code),
            title: Text(S.sourceCode),
            subtitle: Text(S.githubUrl),
            trailing: Icon(Icons.copy),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: S.githubUrl));
              _snack(S.copied);
            },
          ),
        ],
      ),
    );
  }
}
