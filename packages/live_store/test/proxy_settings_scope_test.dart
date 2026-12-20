import 'package:live_store/live_store.dart';
import 'package:test/test.dart';

void main() {
  test('network proxy settings stay on this device', () {
    final proxySettings = <Setting<Object>>[
      Settings.enableProxy,
      Settings.proxyHost,
      Settings.proxyPort,
      Settings.enableAppProxy,
      Settings.appProxyHost,
      Settings.appProxyPort,
    ];

    expect(proxySettings.map((setting) => setting.scope), everyElement(SettingScope.local));
  });
}
