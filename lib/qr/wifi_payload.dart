import '../strings.dart';

/// Wi-Fi network QR payload ("WIFI:T:WPA;S:name;P:secret;;"), the format
/// understood by Android and iOS cameras.
enum WifiSecurity {
  wpa('WPA'),
  wep('WEP'),
  none('nopass');

  final String code;

  const WifiSecurity(this.code);

  String get label => switch (this) {
        WifiSecurity.wpa => 'WPA/WPA2/WPA3',
        WifiSecurity.wep => 'WEP',
        WifiSecurity.none => S.wifiOpen,
      };
}

class WifiConfig {
  final String ssid;
  final String password;
  final WifiSecurity security;
  final bool hidden;

  const WifiConfig({
    this.ssid = '',
    this.password = '',
    this.security = WifiSecurity.wpa,
    this.hidden = false,
  });

  WifiConfig copyWith({
    String? ssid,
    String? password,
    WifiSecurity? security,
    bool? hidden,
  }) =>
      WifiConfig(
        ssid: ssid ?? this.ssid,
        password: password ?? this.password,
        security: security ?? this.security,
        hidden: hidden ?? this.hidden,
      );

  /// Empty string when there is no network name yet.
  String toPayload() {
    if (ssid.isEmpty) return '';
    final b = StringBuffer('WIFI:T:${security.code};S:${_escape(ssid)};');
    if (security != WifiSecurity.none) b.write('P:${_escape(password)};');
    if (hidden) b.write('H:true;');
    b.write(';');
    return b.toString();
  }

  static bool looksLikeWifi(String text) =>
      text.length > 5 && text.substring(0, 5).toUpperCase() == 'WIFI:';

  /// Parses a WIFI: payload; returns null if [text] is not one.
  static WifiConfig? parse(String text) {
    if (!looksLikeWifi(text)) return null;
    final fields = <String, String>{};
    final body = text.substring(5);
    final part = StringBuffer();
    var escaped = false;
    void flush() {
      final s = part.toString();
      part.clear();
      final i = _unescapedColon(s);
      if (i <= 0) return;
      fields[s.substring(0, i).toUpperCase()] = _unescape(s.substring(i + 1));
    }

    for (final ch in body.split('')) {
      if (escaped) {
        part.write('\\$ch');
        escaped = false;
      } else if (ch == '\\') {
        escaped = true;
      } else if (ch == ';') {
        flush();
      } else {
        part.write(ch);
      }
    }
    if (part.isNotEmpty) flush();

    final t = (fields['T'] ?? '').toUpperCase();
    final security = t == 'WEP'
        ? WifiSecurity.wep
        : (t.isEmpty || t == 'NOPASS')
            ? (fields['P']?.isNotEmpty == true ? WifiSecurity.wpa : WifiSecurity.none)
            : WifiSecurity.wpa;
    return WifiConfig(
      ssid: fields['S'] ?? '',
      password: fields['P'] ?? '',
      security: security,
      hidden: (fields['H'] ?? '').toLowerCase() == 'true',
    );
  }

  static int _unescapedColon(String s) {
    for (var i = 0; i < s.length; i++) {
      if (s[i] == '\\') {
        i++;
        continue;
      }
      if (s[i] == ':') return i;
    }
    return -1;
  }

  static String _escape(String s) =>
      s.replaceAllMapped(RegExp(r'([\\;,:"])'), (m) => '\\${m[1]}');

  static String _unescape(String s) =>
      s.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);

  @override
  bool operator ==(Object other) =>
      other is WifiConfig &&
      other.ssid == ssid &&
      other.password == password &&
      other.security == security &&
      other.hidden == hidden;

  @override
  int get hashCode => Object.hash(ssid, password, security, hidden);
}
