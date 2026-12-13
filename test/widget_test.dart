import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tontonin_2011/main.dart';

void main() {
  testWidgets('halaman awal menampilkan logo dan nama aplikasi', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Tontonin'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
