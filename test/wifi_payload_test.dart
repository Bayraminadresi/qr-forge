import 'package:flutter_test/flutter_test.dart';
import 'package:qr_atolye/qr/wifi_payload.dart';

void main() {
  test('builds a WPA payload', () {
    const c = WifiConfig(ssid: 'Ev', password: '12345678');
    expect(c.toPayload(), 'WIFI:T:WPA;S:Ev;P:12345678;;');
  });

  test('open network omits the password', () {
    const c = WifiConfig(ssid: 'Kafe', password: 'x', security: WifiSecurity.none);
    expect(c.toPayload(), 'WIFI:T:nopass;S:Kafe;;');
  });

  test('hidden flag and special characters are escaped', () {
    const c = WifiConfig(ssid: 'a;b,c', password: r'p:"q\', hidden: true);
    expect(c.toPayload(), r'WIFI:T:WPA;S:a\;b\,c;P:p\:\"q\\;H:true;;');
  });

  test('empty SSID gives empty payload', () {
    expect(const WifiConfig(password: 'x').toPayload(), '');
  });

  test('parse round-trips every combination', () {
    for (final s in WifiSecurity.values) {
      for (final h in [false, true]) {
        final c = WifiConfig(
          ssid: r'Ağ;adı:"1"\',
          password: s == WifiSecurity.none ? '' : r'şi,fre;:\',
          security: s,
          hidden: h,
        );
        expect(WifiConfig.parse(c.toPayload()), c, reason: '$s $h');
      }
    }
  });

  test('parse accepts field order and lowercase prefix from other apps', () {
    final c = WifiConfig.parse('wifi:S:Office;P:secret;T:WEP;;');
    expect(c, const WifiConfig(ssid: 'Office', password: 'secret', security: WifiSecurity.wep));
  });

  test('non-wifi text is not parsed', () {
    expect(WifiConfig.parse('https://example.com'), isNull);
  });
}
