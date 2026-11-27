import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../qr/wifi_payload.dart';
import '../services/qr_scanner.dart';
import '../state/editor_state.dart';
import '../strings.dart';

/// Opens the camera scanner and shows what was read.
Future<void> scanAndShow(BuildContext context, EditorState editor) async {
  final text = await QrScanner.scan(prompt: S.scanPrompt);
  if (text == null || !context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _ScanResultSheet(text: text, editor: editor),
  );
}

class _ScanResultSheet extends StatefulWidget {
  final String text;
  final EditorState editor;

  const _ScanResultSheet({required this.text, required this.editor});

  @override
  State<_ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends State<_ScanResultSheet> {
  bool _showPassword = false;

  Future<void> _copy(String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = widget.text;
    final wifi = WifiConfig.parse(text);
    final isUrl = QrScanner.isWebUrl(text);

    Widget body;
    if (wifi != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.wifi),
            title: Text(wifi.ssid.isEmpty ? '-' : wifi.ssid),
            subtitle: Text(S.wifiSsid),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline),
            title: Text(wifi.security.label),
            subtitle: Text(S.scanSecurity),
          ),
          if (wifi.security != WifiSecurity.none)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.key),
              title: Text(_showPassword
                  ? wifi.password
                  : '•' * wifi.password.length.clamp(4, 16)),
              subtitle: Text(S.wifiPassword),
              trailing: IconButton(
                tooltip: _showPassword ? S.wifiHidePassword : S.wifiShowPassword,
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          if (wifi.hidden)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.visibility_off_outlined),
              title: Text(S.wifiHidden),
            ),
        ],
      );
    } else {
      body = Card.outlined(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SelectableText(text, style: theme.textTheme.bodyLarge),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  wifi != null
                      ? Icons.wifi
                      : isUrl
                          ? Icons.link
                          : Icons.notes,
                  color: theme.colorScheme.primary,
                ),
                SizedBox(width: 8),
                Text(
                  wifi != null
                      ? S.scanTypeWifi
                      : isUrl
                          ? S.scanTypeUrl
                          : S.scanTypeText,
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
            SizedBox(height: 12),
            body,
            SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isUrl)
                  FilledButton.icon(
                    onPressed: () async {
                      final ok = await QrScanner.openUrl(text.trim());
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(S.scanOpenFailed)),
                        );
                      }
                    },
                    icon: Icon(Icons.open_in_browser),
                    label: Text(S.scanOpen),
                  ),
                if (wifi != null && wifi.security != WifiSecurity.none)
                  FilledButton.icon(
                    onPressed: () => _copy(wifi.password, S.scanPasswordCopied),
                    icon: Icon(Icons.key),
                    label: Text(S.scanCopyPassword),
                  ),
                FilledButton.tonalIcon(
                  onPressed: () => _copy(text, S.scanCopied),
                  icon: Icon(Icons.copy),
                  label: Text(S.scanCopy),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
                  icon: Icon(Icons.share),
                  label: Text(S.share),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    widget.editor.setText(text);
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.edit),
                  label: Text(S.scanEdit),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
