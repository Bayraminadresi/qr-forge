import 'package:flutter/material.dart';

import '../models/qr_style.dart';
import '../qr/palette.dart';
import '../qr/qr_matrix.dart';
import '../qr/templates.dart';
import '../services/logo_store.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import 'qr_preview.dart';

Future<void> showStyleSheet(BuildContext context, EditorState editor) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) =>
          _StyleSheetBody(editor: editor, scrollController: scrollController),
    ),
  );
}

class _StyleSheetBody extends StatefulWidget {
  final EditorState editor;
  final ScrollController scrollController;

  const _StyleSheetBody({required this.editor, required this.scrollController});

  @override
  State<_StyleSheetBody> createState() => _StyleSheetBodyState();
}

class _StyleSheetBodyState extends State<_StyleSheetBody> {
  static final QrMatrix _sample = QrMatrix.build('QR', hasLogo: false);
  late final TextEditingController _fgHex;
  late final TextEditingController _bgHex;
  late final TextEditingController _caption;

  EditorState get editor => widget.editor;

  @override
  void initState() {
    super.initState();
    _fgHex = TextEditingController(text: _hex(editor.style.fg));
    _bgHex = TextEditingController(text: _hex(editor.style.bg));
    _caption = TextEditingController(text: editor.style.caption);
    editor.addListener(_syncHex);
  }

  @override
  void dispose() {
    editor.removeListener(_syncHex);
    _fgHex.dispose();
    _bgHex.dispose();
    _caption.dispose();
    super.dispose();
  }

  void _setCaption(String value) {
    editor.setStyle(editor.style.copyWith(caption: value));
  }

  static String _hex(Color c) =>
      (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  static final RegExp _hexRe = RegExp(r'^[0-9A-Fa-f]{6}$');

  /// Mirrors color changes from outside (palette, template, reset) into the hex fields.
  void _syncHex() {
    final fg = _hex(editor.style.fg);
    final bg = _hex(editor.style.bg);
    if (_fgHex.text.toUpperCase() != fg) _fgHex.text = fg;
    if (_bgHex.text.toUpperCase() != bg) _bgHex.text = bg;
    if (_caption.text != editor.style.caption) {
      _caption.text = editor.style.caption;
    }
  }

  void _applyHex(String value, {required bool foreground}) {
    if (!_hexRe.hasMatch(value)) return;
    final color = Color(0xFF000000 | int.parse(value, radix: 16));
    editor.setStyle(
      foreground ? editor.style.copyWith(fg: color) : editor.style.copyWith(bg: color),
    );
  }

  Future<void> _addLogo() async {
    try {
      final path = await LogoStore.pickAndCopy();
      if (path == null) return;
      await editor.setLogo(path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(S.logoFailed)));
    }
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _card({
    required String label,
    required QrStyle style,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 88,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            children: [
              QrPreview(
                matrix: _sample,
                style: style.copyWith(caption: ''),
                size: 64,
              ),
              const SizedBox(height: 4),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorRow({required bool foreground}) {
    final current = foreground ? editor.style.fg : editor.style.bg;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in qrPalette)
              GestureDetector(
                onTap: () => editor.setStyle(
                  foreground
                      ? editor.style.copyWith(fg: c)
                      : editor.style.copyWith(bg: c),
                ),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: c.toARGB32() == current.toARGB32()
                          ? scheme.primary
                          : scheme.outlineVariant,
                      width: c.toARGB32() == current.toARGB32() ? 4 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 200,
          child: TextField(
            controller: foreground ? _fgHex : _bgHex,
            maxLength: 6,
            decoration: const InputDecoration(
              prefixText: '#',
              hintText: S.hexHint,
              border: OutlineInputBorder(),
              isDense: true,
              counterText: '',
            ),
            onChanged: (v) => _applyHex(v, foreground: foreground),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: editor,
      builder: (context, _) {
        final style = editor.style;
        const patternNames = {
          DataPattern.square: S.patternSquare,
          DataPattern.rounded: S.patternRounded,
          DataPattern.dots: S.patternDots,
          DataPattern.fluid: S.patternFluid,
        };
        const eyeNames = {
          EyeStyle.square: S.eyeSquare,
          EyeStyle.rounded: S.eyeRounded,
          EyeStyle.circle: S.eyeCircle,
        };
        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _title(S.templates),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final t in qrTemplates)
                    _card(
                      label: t.name,
                      style: t.style,
                      selected: t.style == style.copyWith(caption: ''),
                      onTap: () => editor
                          .setStyle(t.style.copyWith(caption: style.caption)),
                    ),
                ],
              ),
            ),
            _title(S.pattern),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final p in DataPattern.values)
                    _card(
                      label: patternNames[p]!,
                      style: style.copyWith(pattern: p),
                      selected: style.pattern == p,
                      onTap: () => editor.setStyle(style.copyWith(pattern: p)),
                    ),
                ],
              ),
            ),
            _title(S.eye),
            Wrap(
              spacing: 8,
              children: [
                for (final e in EyeStyle.values)
                  ChoiceChip(
                    label: Text(eyeNames[e]!),
                    selected: style.eye == e,
                    onSelected: (_) => editor.setStyle(style.copyWith(eye: e)),
                  ),
              ],
            ),
            _title(S.captionTitle),
            TextField(
              controller: _caption,
              maxLength: QrStyle.captionMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: S.captionHint,
                helperText: S.captionHelper,
                border: const OutlineInputBorder(),
                isDense: true,
                prefixIcon: const Icon(Icons.short_text),
                suffixIcon: style.hasCaption
                    ? IconButton(
                        tooltip: S.removeLogo,
                        icon: const Icon(Icons.close),
                        onPressed: () => _setCaption(''),
                      )
                    : null,
              ),
              onChanged: _setCaption,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in S.captionSuggestions)
                  ActionChip(
                    label: Text(c),
                    onPressed: () => _setCaption(c),
                  ),
              ],
            ),
            _title(S.fgColor),
            _colorRow(foreground: true),
            _title(S.bgColor),
            _colorRow(foreground: false),
            _title(S.logo),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _addLogo,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(editor.logoPath == null ? S.addLogo : S.changeLogo),
                ),
                if (editor.logoPath != null)
                  TextButton.icon(
                    onPressed: editor.clearLogo,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text(S.removeLogo),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: editor.resetStyle,
                icon: const Icon(Icons.restart_alt),
                label: const Text(S.resetStyle),
              ),
            ),
          ],
        );
      },
    );
  }
}
