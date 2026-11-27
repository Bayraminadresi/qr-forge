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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.tabSettings)),
      body: ListView(
        children: [
          ListTile(
            title: const Text(S.exportSize),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<int>(
                segments: [
                  for (final s in SettingsService.exportSizes)
                    ButtonSegment(value: s, label: Text('$s')),
                ],
                selected: {settings.exportSize},
                onSelectionChanged: (v) async {
                  await settings.setExportSize(v.first);
                  setState(() {});
                },
              ),
            ),
          ),
          SwitchListTile(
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
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text(S.privacy),
            subtitle: Text(S.privacyText),
          ),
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
