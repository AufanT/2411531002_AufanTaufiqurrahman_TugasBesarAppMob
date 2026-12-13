import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontonin_2011/pages/login_page.dart';

import 'fakes.dart';

void main() {
  testWidgets('login: validasi form, lalu pesan error dari AuthService', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: auth)));
    final tombol = find.widgetWithText(FilledButton, 'Masuk');

    // Form kosong: pesan validasi muncul dan AuthService tidak dipanggil.
    await tester.tap(tombol);
    await tester.pump();
    expect(find.text('Format email tidak valid.'), findsOneWidget);
    expect(find.text('Password minimal 6 karakter.'), findsOneWidget);
    expect(auth.panggilanLogin, 0);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'uji@contoh.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'rahasia123',
    );
    await tester.tap(tombol);
    await tester.pumpAndSettle();

    expect(auth.panggilanLogin, 1);
    expect(find.text('Email atau password salah.'), findsOneWidget);
  });
}
