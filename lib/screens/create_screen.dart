import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/export_format.dart';
import '../qr/contrast.dart';
import '../qr/qr_image_exporter.dart';
import '../qr/wifi_payload.dart';
import '../services/export_service.dart';
import '../services/history_db.dart';
import '../services/settings_service.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import '../widgets/qr_preview.dart';
import '../widgets/scan_result_sheet.dart';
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

enum _InputMode { text, wifi }

class _CreateScreenState extends State<CreateScreen> {
  late final TextEditingController _controller;
  final TextEditingController _ssid = TextEditingController();
  final TextEditingController _wifiPassword = TextEditingController();
  bool _busy = false;
  _InputMode _mode = _InputMode.text;
  WifiConfig _wifi = const WifiConfig();
  bool _showPassword = false;

  EditorState get editor => widget.editor;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    editor.addListener(_syncController);
    _syncController();
  }

  /// Keeps the inputs in step with the editor (history, share intent, scanner).
  void _syncController() {
    final text = editor.text;
    if (WifiConfig.looksLikeWifi(text)) {
      if (text != _wifi.toPayload()) {
        final parsed = WifiConfig.parse(text)!;
        _wifi = parsed;
        _ssid.text = parsed.ssid;
        _wifiPassword.text = parsed.password;
      }
      if (_mode != _InputMode.wifi && mounted) {
        setState(() => _mode = _InputMode.wifi);
      }
      return;
    }
    if (_mode == _InputMode.wifi && text.isNotEmpty && mounted) {
      setState(() => _mode = _InputMode.text);
    }
    if (_mode == _InputMode.text && _controller.text != text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  void _setMode(_InputMode mode) {
    if (mode == _mode) return;
    setState(() => _mode = mode);
    if (mode == _InputMode.wifi) {
      editor.setText(_wifi.toPayload());
    } else {
      _controller.clear();
      editor.setText('');
    }
  }

  void _updateWifi(WifiConfig c) {
    setState(() => _wifi = c);
    editor.setText(c.toPayload());
  }

  @override
  void dispose() {
    editor.removeListener(_syncController);
    _controller.dispose();
    _ssid.dispose();
    _wifiPassword.dispose();
    super.dispose();
  }

  Widget _textInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              onPressed: editor.text.isEmpty ? null : () => editor.setText(''),
              icon: const Icon(Icons.clear_all),
              label: const Text(S.clear),
            ),
          ],
        ),
      ],
    );
  }

  Widget _wifiInput() {
    final noPass = _wifi.security == WifiSecurity.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _ssid,
          decoration: const InputDecoration(
            labelText: S.wifiSsid,
            hintText: S.wifiSsidHint,
            prefixIcon: Icon(Icons.wifi),
            border: OutlineInputBorder(),
            filled: true,
          ),
          onChanged: (v) => _updateWifi(_wifi.copyWith(ssid: v)),
        ),
        const SizedBox(height: 12),
        SegmentedButton<WifiSecurity>(
          showSelectedIcon: false,
          segments: [
            for (final s in WifiSecurity.values)
              ButtonSegment(value: s, label: Text(s.label)),
          ],
          selected: {_wifi.security},
          onSelectionChanged: (v) => _updateWifi(_wifi.copyWith(security: v.first)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _wifiPassword,
          enabled: !noPass,
          obscureText: !_showPassword,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: S.wifiPassword,
            prefixIcon: const Icon(Icons.key),
            border: const OutlineInputBorder(),
            filled: true,
            suffixIcon: IconButton(
              tooltip: _showPassword ? S.wifiHidePassword : S.wifiShowPassword,
              icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          onChanged: (v) => _updateWifi(_wifi.copyWith(password: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(S.wifiHidden),
          subtitle: const Text(S.wifiHiddenSub),
          value: _wifi.hidden,
          onChanged: (v) => _updateWifi(_wifi.copyWith(hidden: v)),
        ),
      ],
    );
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
      appBar: AppBar(
        title: const Text(S.appName),
        actions: [
          IconButton(
            tooltip: S.scan,
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => scanAndShow(context, editor),
          ),
        ],
      ),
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
                  SegmentedButton<_InputMode>(
                    segments: const [
                      ButtonSegment(
                        value: _InputMode.text,
                        icon: Icon(Icons.link),
                        label: Text(S.modeText),
                      ),
                      ButtonSegment(
                        value: _InputMode.wifi,
                        icon: Icon(Icons.wifi),
                        label: Text(S.modeWifi),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (v) => _setMode(v.first),
                  ),
                  const SizedBox(height: 16),
                  if (_mode == _InputMode.text) _textInput() else _wifiInput(),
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
                        ? S.fileInfo(
                            format.label,
                            widget.settings.exportSize,
                            exportHeight(
                                editor.style, widget.settings.exportSize),
                          )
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
