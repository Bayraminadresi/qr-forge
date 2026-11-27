import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../qr/qr_matrix.dart';
import '../qr/wifi_payload.dart';
import '../services/export_service.dart';
import '../services/history_db.dart';
import '../services/logo_store.dart';
import '../services/settings_service.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryDb history;
  final EditorState editor;
  final SettingsService settings;
  final VoidCallback onOpen;

  const HistoryScreen({
    super.key,
    required this.history,
    required this.editor,
    required this.settings,
    required this.onOpen,
  });

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _search = TextEditingController();
  List<HistoryEntry> _entries = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    final list = await widget.history.getAll(query: _search.text.trim());
    if (!mounted) return;
    setState(() {
      _entries = list;
      _loaded = true;
    });
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// Wi-Fi entries show the network name instead of the raw payload (and never the password).
  static String _displayTitle(String text) {
    final wifi = WifiConfig.parse(text);
    return wifi == null ? text : S.wifiTitle(wifi.ssid);
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _formatDate(DateTime d) =>
      '${_two(d.day)}.${_two(d.month)}.${d.year} ${_two(d.hour)}:${_two(d.minute)}';

  Future<void> _open(HistoryEntry e) async {
    await widget.editor.loadEntry(e);
    widget.onOpen();
  }

  Future<void> _delete(HistoryEntry e) async {
    await widget.history.delete(e.id);
    final logo = e.logoPath;
    if (logo != null) {
      await LogoStore.deleteIfUnused(logo, widget.history, widget.editor);
    }
    await refresh();
    _snack(S.deleted);
  }

  Future<void> _share(HistoryEntry e) async {
    try {
      ui.Image? logo;
      final path = e.logoPath;
      if (path != null && await File(path).exists()) {
        logo = await LogoStore.loadUiImage(path);
      }
      final file = await ExportService.build(
        matrix: QrMatrix.build(e.text, hasLogo: logo != null),
        style: e.style,
        logoImage: logo,
        logoPath: logo == null ? null : path,
        format: widget.settings.exportFormat,
        sizePx: widget.settings.exportSize,
      );
      await ExportService.share(file);
      if (widget.settings.historyEnabled) {
        await widget.history.upsert(e.text, e.style, e.logoPath);
        await refresh();
      }
    } catch (_) {
      _snack(S.shareFailed);
    }
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.clearAll),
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
    await refresh();
    _snack(S.historyCleared);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.tabHistory),
        actions: [
          IconButton(
            tooltip: S.clearAll,
            onPressed: _entries.isEmpty && _search.text.isEmpty ? null : _clearAll,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              controller: _search,
              hintText: S.searchHint,
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (_) => refresh(),
            ),
          ),
          Expanded(
            child: !_loaded
                ? const SizedBox.shrink()
                : _entries.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _search.text.isEmpty ? S.historyEmpty : S.noResults,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _entries.length,
                        itemBuilder: (context, i) {
                          final e = _entries[i];
                          return ListTile(
                            key: ValueKey(e.id),
                            leading: _Thumb(entry: e),
                            title: Text(
                              _displayTitle(e.text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(_formatDate(e.createdAt)),
                            onTap: () => _open(e),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'share') _share(e);
                                if (v == 'delete') _delete(e);
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'share', child: Text(S.share)),
                                PopupMenuItem(value: 'delete', child: Text(S.delete)),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

/// 56px thumbnail redrawn from the stored entry.
class _Thumb extends StatefulWidget {
  final HistoryEntry entry;

  const _Thumb({required this.entry});

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  QrMatrix? _matrix;
  ui.Image? _logo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final e = widget.entry;
    ui.Image? logo;
    final path = e.logoPath;
    if (path != null && await File(path).exists()) {
      try {
        logo = await LogoStore.loadUiImage(path);
      } catch (_) {}
    }
    QrMatrix? matrix;
    try {
      matrix = QrMatrix.build(e.text, hasLogo: logo != null);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _matrix = matrix;
      _logo = logo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return QrPreview(
      matrix: _matrix,
      style: widget.entry.style.copyWith(caption: ''),
      logo: _logo,
      size: 56,
    );
  }
}
