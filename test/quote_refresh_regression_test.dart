import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/widgets/quote_card.dart';
import 'package:kebiasaanku/widgets/warm_theme.dart';

void main() {
  testWidgets(
      'Refresh replaces Indonesian API quote without setState exception',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var calls = 0;
    final api = ApiService(client: MockClient((request) async {
      if (request.url.host == 'dummyjson.com') {
        calls++;
        return http.Response(
            calls == 1
                ? '{"quote":"Start today","author":"Example"}'
                : '{"quote":"Keep going","author":"Example"}',
            200);
      }
      expect(request.url.queryParameters['langpair'], 'en|id');
      return http.Response(
          calls == 1
              ? '{"responseStatus":200,"responseData":{"translatedText":"Mulai hari ini"}}'
              : '{"responseStatus":200,"responseData":{"translatedText":"Teruslah melangkah"}}',
          200);
    }));
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<ApiService>.value(value: api),
          Provider<SharedPreferences>.value(value: prefs),
        ],
        child: MaterialApp(
            theme: WarmPalette.light.theme,
            home: const Scaffold(body: QuoteCard()))));
    await tester.pumpAndSettle();
    expect(find.text('“Mulai hari ini”'), findsOneWidget);
    await tester.tap(find.byTooltip('Muat ulang kutipan'));
    await tester.pumpAndSettle();
    expect(find.text('“Teruslah melangkah”'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(calls, 2);
    await tester.pumpWidget(const SizedBox());
    api.dispose();
  });
}
