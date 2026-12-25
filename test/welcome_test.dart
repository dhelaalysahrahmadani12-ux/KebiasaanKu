import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/pages/welcome_page.dart';
import 'package:kebiasaanku/widgets/warm_theme.dart';

void main() {
  testWidgets('Welcome memiliki tombol menuju Login', (tester) async {
    await tester.pumpWidget(
        MaterialApp(theme: WarmPalette.light.theme, home: const WelcomePage()));
    expect(find.text('Mulai sekarang'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mulai sekarang'), 120);
    await tester.tap(find.text('Mulai sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
