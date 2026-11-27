import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/qr_style.dart';
import '../services/history_db.dart';
import '../services/logo_store.dart';
import '../services/settings_service.dart';
import '../state/editor_state.dart';
import '../strings.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsService settings;
  final EditorState editor;
  final HistoryDb history;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.editor,
    required this.history,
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
        icon: const Icon(Icons.delete_forever_outlined),
        title: const Text(S.deleteHistory),
        content: const Text(S.clearAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.history.deleteAll();
    await LogoStore.cleanupOrphans(widget.history, keepPath: widget.editor.logoPath);
    _snack(S.historyCleared);
  }

  Widget _header(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.tabSettings)),
      body: ListView(
        children: [
          _header(S.sectionHistory),
          SwitchListTile(
            secondary: const Icon(Icons.history),
            title: const Text(S.keepHistory),
            subtitle: const Text(S.keepHistorySub),
            value: settings.historyEnabled,
            onChanged: (v) async {
              await settings.setHistoryEnabled(v);
              setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined),
            title: const Text(S.deleteHistory),
            onTap: _deleteHistory,
          ),
          const Divider(),
          _header(S.sectionDefaultStyle),
          ListTile(
            leading: const Icon(Icons.bookmark_add_outlined),
            title: const Text(S.makeDefault),
            onTap: () async {
              await settings.setDefaultStyle(widget.editor.style);
              _snack(S.madeDefault);
            },
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text(S.resetDefault),
            onTap: () async {
              await settings.setDefaultStyle(QrStyle.defaults);
              _snack(S.defaultReset);
            },
          ),
          const Divider(),
          _header(S.sectionAbout),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(S.version),
            subtitle: Text(S.appVersion),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text(S.sourceCode),
            subtitle: const Text(S.githubUrl),
            trailing: const Icon(Icons.copy),
            onTap: () async {
              await Clipboard.setData(const ClipboardData(text: S.githubUrl));
              _snack(S.copied);
            },
          ),
        ],
      ),
    );
  }
}
