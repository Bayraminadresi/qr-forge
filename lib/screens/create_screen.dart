import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/export_format.dart';
import '../qr/contrast.dart';
import '../services/export_service.dart';
import '../services/history_db.dart';
import '../services/settings_service.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';
import '../widgets/style_sheet.dart';

class CreateScreen extends StatefulWidget {
  final EditorState editor;
  final SettingsService settings;
  final HistoryDb history;

  const CreateScreen({
    super.key,
    required this.editor,
    required this.settings,
    required this.history,
  });

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  late final TextEditingController _controller;
  bool _busy = false;

  EditorState get editor => widget.editor;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: editor.text);
    editor.addListener(_syncController);
  }

  void _syncController() {
    if (_controller.text != editor.text) {
      _controller.value = TextEditingValue(
        text: editor.text,
        selection: TextSelection.collapsed(offset: editor.text.length),
      );
    }
  }

  @override
  void dispose() {
    editor.removeListener(_syncController);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text;
    if (text == null || text.isEmpty) {
      _snack(S.clipboardEmpty);
      return;
    }
    editor.setText(text);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _export({required bool share}) async {
    final matrix = editor.matrix;
    if (matrix == null || _busy) return;
    setState(() => _busy = true);
    final text = editor.text;
    final style = editor.style;
    final logoPath = editor.logoPath;
    try {
      final file = await ExportService.build(
        matrix: matrix,
        style: style,
        logoImage: editor.logoImage,
        logoPath: logoPath,
        format: widget.settings.exportFormat,
        sizePx: widget.settings.exportSize,
      );
      bool ok;
      if (share) {
        try {
          await ExportService.share(file);
          ok = true;
        } catch (_) {
          ok = false;
        }
        if (!ok) _snack(S.shareFailed);
      } else {
        final r = await ExportService.save(file);
        ok = r == SaveResult.savedToGallery || r == SaveResult.savedToFile;
        if (r == SaveResult.savedToGallery) _snack(S.saved);
        if (r == SaveResult.savedToFile) _snack(S.savedFile);
        if (r == SaveResult.failed) _snack(S.saveFailed);
      }
      if (ok && widget.settings.historyEnabled) {
        await widget.history.upsert(text, style, logoPath);
      }
    } catch (_) {
      _snack(share ? S.shareFailed : S.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _preview(double size) {
    final scheme = Theme.of(context).colorScheme;
    if (editor.tooLong) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: scheme.error, size: 40),
              const SizedBox(height: 8),
              Text(
                S.tooLong,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error),
              ),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: QrPreview(
        matrix: editor.matrix,
        style: editor.style,
        logo: editor.logoImage,
        size: size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text(S.appName)),
      body: ListenableBuilder(
        listenable: editor,
        builder: (context, _) {
          final warnings = contrastWarnings(editor.style.fg, editor.style.bg);
          final canExport = editor.canExport && !_busy;
          final format = widget.settings.exportFormat;
          return LayoutBuilder(
            builder: (context, constraints) {
              final previewSize =
                  math.min((constraints.maxWidth - 64) * 0.9, 360.0);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      labelText: S.inputLabel,
                      hintText: S.inputHint,
                      prefixIcon: const Icon(Icons.link),
                      border: const OutlineInputBorder(),
                      filled: true,
                      suffixIcon: editor.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: S.clear,
                              icon: const Icon(Icons.close),
                              onPressed: () => editor.setText(''),
                            ),
                    ),
                    onChanged: editor.setText,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _paste,
                        icon: const Icon(Icons.content_paste),
                        label: const Text(S.paste),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: editor.text.isEmpty
                            ? null
                            : () => editor.setText(''),
                        icon: const Icon(Icons.clear_all),
                        label: const Text(S.clear),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card.outlined(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(child: _preview(previewSize)),
                    ),
                  ),
                  if (warnings.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Card.filled(
                      color: scheme.tertiaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            for (final w in warnings)
                              ListTile(
                                dense: true,
                                leading: Icon(
                                  Icons.warning_amber_rounded,
                                  color: scheme.onTertiaryContainer,
                                ),
                                title: Text(
                                  w == ContrastWarning.low
                                      ? S.warnLowContrast
                                      : S.warnInverted,
                                  style: TextStyle(
                                    color: scheme.onTertiaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(S.fileTypeLabel, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<ExportFormat>(
                    showSelectedIcon: false,
                    segments: [
                      for (final f in ExportFormat.values)
                        ButtonSegment(value: f, label: Text(f.label)),
                    ],
                    selected: {format},
                    onSelectionChanged: (v) async {
                      await widget.settings.setExportFormat(v.first);
                      if (mounted) setState(() {});
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(S.exportSizeLabel, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final s in SettingsService.exportSizes)
                        ButtonSegment(value: s, label: Text('$s px')),
                    ],
                    selected: {widget.settings.exportSize},
                    onSelectionChanged: format.isRaster
                        ? (v) async {
                            await widget.settings.setExportSize(v.first);
                            if (mounted) setState(() {});
                          }
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    format.isRaster
                        ? S.fileInfo(format.label, widget.settings.exportSize)
                        : S.fileInfoSvg,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => showStyleSheet(context, editor),
                    icon: const Icon(Icons.palette_outlined),
                    label: const Text(S.style),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed:
                              canExport ? () => _export(share: false) : null,
                          icon: const Icon(Icons.download),
                          label: const Text(S.save),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed:
                              canExport ? () => _export(share: true) : null,
                          icon: const Icon(Icons.share),
                          label: const Text(S.share),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
