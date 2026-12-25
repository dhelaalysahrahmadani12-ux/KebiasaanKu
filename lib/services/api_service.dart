import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  Future<Quote?> randomQuote() async {
    final res = await _client
        .get(Uri.https('dummyjson.com', '/quotes/random'))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final json = jsonDecode(res.body);
    if (json is! Map<String, dynamic>) return null;
    final quote = Quote.fromJson(json);
    return quote.text.trim().isEmpty ? null : quote;
  }

  // Translate only public quote text; never send user or habit information.
  Future<Quote?> translateIndonesian(Quote original) async {
    final source = original.text.trim();
    if (source.isEmpty || utf8.encode(source).length > 500) return null;
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': source,
      'langpair': 'en|id',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 7));
    if (res.statusCode != 200) return null;
    final body = jsonDecode(res.body);
    if (body is! Map<String, dynamic> ||
        body['responseStatus'].toString() != '200') {
      return null;
    }
    final data = body['responseData'];
    if (data is! Map<String, dynamic>) return null;
    final raw = data['translatedText'];
    if (raw is! String) return null;
    final translated = raw
        .trim()
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&');
    if (translated.isEmpty ||
        translated.toLowerCase() == source.toLowerCase()) {
      return null;
    }
    if (translated.toUpperCase().contains('MYMEMORY WARNING')) return null;
    return Quote(text: translated, author: original.author);
  }

  // Only anonymous demonstration data. No user credentials or habit data.
  Future<int> simulatePost() async {
    final res = await _client
        .post(Uri.https('jsonplaceholder.typicode.com', '/todos'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': 'KebiasaanKu API exercise',
              'completed': false,
              'userId': 1
            }))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    return (jsonDecode(res.body)['id'] as num).toInt();
  }

  void dispose() => _client.close();
}
