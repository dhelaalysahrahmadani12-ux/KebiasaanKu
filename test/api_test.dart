import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/models/quote.dart';
import 'dart:convert';

void main() {
  test('Quote JSON round-trip', () {
    final q = Quote.fromJson({'quote': 'Keep going', 'author': 'Example'});
    expect(q.toJson(), {'quote': 'Keep going', 'author': 'Example'});
  });
  test('GET random quote parses public response', () async {
    final api = ApiService(client: MockClient((r) async {
      expect(r.method, 'GET');
      expect(r.url.path, '/quotes/random');
      return http.Response('{"quote":"Keep going","author":"Example"}', 200);
    }));
    expect((await api.randomQuote())!.text, 'Keep going');
    api.dispose();
  });
  test('GET empty quote returns null', () async {
    final api = ApiService(
        client: MockClient((_) async => http.Response('{"quote":""}', 200)));
    expect(await api.randomQuote(), isNull);
    api.dispose();
  });
  test('HTTP failure throws', () async {
    final api =
        ApiService(client: MockClient((_) async => http.Response('{}', 503)));
    await expectLater(api.randomQuote(), throwsException);
    api.dispose();
  });
  test('POST anonymous simulation sends JSON', () async {
    final api = ApiService(client: MockClient((r) async {
      expect(r.method, 'POST');
      expect(r.url.host, 'jsonplaceholder.typicode.com');
      expect(jsonDecode(r.body), {
        'title': 'KebiasaanKu API exercise',
        'completed': false,
        'userId': 1
      });
      return http.Response('{"id":201}', 201);
    }));
    expect(await api.simulatePost(), 201);
    api.dispose();
  });
}
