import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tontonin_2011/providers/settings_provider.dart';

void main() {
  test('default gelap, dan pilihan terang tersimpan', () async {
    // Penyimpanan palsu di memori, mulai dari kosong.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs);
    expect(settings.isDark, isTrue);

    await settings.setDark(false);
    expect(settings.isDark, isFalse);

    // Provider baru meniru aplikasi yang dibuka ulang.
    expect(SettingsProvider(prefs).isDark, isFalse);
  });
}
