import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';

import '../models/qr_style.dart';
import 'qr_matrix.dart';

/// Builds a vector SVG with the same geometry as [QrArtPainter].
/// Coordinates are in module units (quiet zone = 4 modules).
String buildQrSvg({
  required QrMatrix matrix,
  required QrStyle style,
  Uint8List? logoBytes,
  String? logoMime,
  required int sizePx,
}) {
  final n = matrix.size;
  final total = n + 8;
  const o = 4.0;

  bool isEye(int r, int c) =>
      (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7);
  bool darkData(int r, int c) {
    if (r < 0 || c < 0 || r >= n || c >= n) return false;
    if (isEye(r, c)) return false;
    return matrix.isDark(r, c);
  }

  final data = StringBuffer();
  for (var r = 0; r < n; r++) {
    for (var c = 0; c < n; c++) {
      if (isEye(r, c) || !matrix.isDark(r, c)) continue;
      final x = o + c;
      final y = o + r;
      switch (style.pattern) {
        case DataPattern.square:
          data.write(_rect(x, y, 1, 1));
          break;
        case DataPattern.rounded:
          data.write(_rrect(x, y, 1, 1, 0.3, 0.3, 0.3, 0.3));
          break;
        case DataPattern.dots:
          data.write(_circle(x + 0.5, y + 0.5, 0.42));
          break;
        case DataPattern.fluid:
          final up = darkData(r - 1, c);
          final down = darkData(r + 1, c);
          final left = darkData(r, c - 1);
          final right = darkData(r, c + 1);
          data.write(_rrect(
            x,
            y,
            1,
            1,
            (!up && !left) ? 0.5 : 0,
            (!up && !right) ? 0.5 : 0,
            (!down && !right) ? 0.5 : 0,
            (!down && !left) ? 0.5 : 0,
          ));
          break;
      }
    }
  }

  final eyes = StringBuffer();
  for (final pos in [
    [o, o],
    [o + n - 7, o],
    [o, o + n - 7],
  ]) {
    eyes.write(_eye(pos[0], pos[1], style.eye));
  }

  final fg = _hex(style.fg);
  final bg = _hex(style.bg);
  final viewH = total * style.aspectHeight;
  final pxH = (sizePx * style.aspectHeight).round();
  final out = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<svg xmlns="http://www.w3.org/2000/svg" '
        'xmlns:xlink="http://www.w3.org/1999/xlink" '
        'width="$sizePx" height="$pxH" viewBox="0 0 $total ${_f(viewH)}">')
    ..writeln('<rect width="$total" height="${_f(viewH)}" fill="$bg"/>')
    ..writeln('<path fill="$fg" d="$data"/>')
    ..writeln('<path fill="$fg" fill-rule="evenodd" d="$eyes"/>');

  if (logoBytes != null && logoMime != null) {
    final box = 0.2 * n;
    final bx = (total - box) / 2;
    out
      ..writeln('<rect x="${_f(bx - 1)}" y="${_f(bx - 1)}" '
          'width="${_f(box + 2)}" height="${_f(box + 2)}" rx="1" ry="1" fill="$bg"/>')
      ..writeln('<image x="${_f(bx)}" y="${_f(bx)}" width="${_f(box)}" height="${_f(box)}" '
          'preserveAspectRatio="xMidYMid meet" '
          'href="data:$logoMime;base64,${base64Encode(logoBytes)}" '
          'xlink:href="data:$logoMime;base64,${base64Encode(logoBytes)}"/>');
  }
  if (style.hasCaption) {
    // Same geometry as QrArtPainter.captionRect with module size 1.
    final w = total.toDouble();
    final left = 4.0, right = w - 4, top = w - 0.5;
    final bottom = w * (1 + QrStyle.captionBandRatio) - 3;
    final h = bottom - top;
    final text = style.caption.trim();
    final maxW = (right - left) - h * 0.8;
    var fontSize = h * 0.5;
    final estimated = text.length * fontSize * 0.62;
    if (estimated > maxW) fontSize *= maxW / estimated;
    out
      ..writeln('<rect x="${_f(left)}" y="${_f(top)}" width="${_f(right - left)}" '
          'height="${_f(h)}" rx="${_f(h * 0.35)}" fill="$fg"/>')
      ..writeln('<text x="${_f(w / 2)}" y="${_f(top + h / 2)}" fill="$bg" '
          'font-family="Roboto, Arial, Helvetica, sans-serif" font-weight="700" '
          'font-size="${_f(fontSize)}" text-anchor="middle" '
          'dominant-baseline="central">${_xml(text)}</text>');
  }
  out.writeln('</svg>');
  return out.toString();
}

String _f(double v) {
  var s = v.toStringAsFixed(3);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s == '-0' ? '0' : s;
}

String _xml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _rect(double x, double y, double w, double h) =>
    'M${_f(x)} ${_f(y)}h${_f(w)}v${_f(h)}h${_f(-w)}z';

/// Rounded rectangle with per-corner radii (top-left, top-right, bottom-right, bottom-left).
String _rrect(double x, double y, double w, double h, double tl, double tr,
    double br, double bl) {
  String arc(double r, double ex, double ey) =>
      r == 0 ? 'L${_f(ex)} ${_f(ey)}' : 'A${_f(r)} ${_f(r)} 0 0 1 ${_f(ex)} ${_f(ey)}';
  return 'M${_f(x + tl)} ${_f(y)}'
      'L${_f(x + w - tr)} ${_f(y)}${arc(tr, x + w, y + tr)}'
      'L${_f(x + w)} ${_f(y + h - br)}${arc(br, x + w - br, y + h)}'
      'L${_f(x + bl)} ${_f(y + h)}${arc(bl, x, y + h - bl)}'
      'L${_f(x)} ${_f(y + tl)}${arc(tl, x + tl, y)}z';
}

String _circle(double cx, double cy, double r) =>
    'M${_f(cx - r)} ${_f(cy)}'
    'a${_f(r)} ${_f(r)} 0 1 0 ${_f(2 * r)} 0'
    'a${_f(r)} ${_f(r)} 0 1 0 ${_f(-2 * r)} 0z';

String _eye(double x, double y, EyeStyle style) {
  switch (style) {
    case EyeStyle.square:
      return _rect(x, y, 7, 7) + _rect(x + 1, y + 1, 5, 5) + _rect(x + 2, y + 2, 3, 3);
    case EyeStyle.rounded:
      return _rrect(x, y, 7, 7, 2, 2, 2, 2) +
          _rrect(x + 1, y + 1, 5, 5, 1.5, 1.5, 1.5, 1.5) +
          _rrect(x + 2, y + 2, 3, 3, 1, 1, 1, 1);
    case EyeStyle.circle:
      return _circle(x + 3.5, y + 3.5, 3.5) +
          _circle(x + 3.5, y + 3.5, 2.5) +
          _circle(x + 3.5, y + 3.5, 1.5);
  }
}
