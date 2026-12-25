import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';
import '../services/api_service.dart';
import 'common.dart';
import 'warm_theme.dart';

class _QuoteView {
  const _QuoteView(this.quote, this.status);
  final Quote quote;
  final String status;
}

class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});
  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  static const _key = 'cached_quote_id_v1';
  // Original Indonesian fallback, not attributed to outside authors.
  static const _local = [
    Quote(
        text:
            'Langkah kecil setiap hari lebih berarti daripada rencana besar yang tidak dimulai.',
        author: 'KebiasaanKu'),
    Quote(
        text:
            'Tidak perlu sempurna. Mulailah lagi dari kebiasaan yang paling sederhana.',
        author: 'KebiasaanKu'),
    Quote(
        text:
            'Rutinitas baik dibangun dari pilihan yang diulangi, bukan dari satu hari yang sempurna.',
        author: 'KebiasaanKu'),
    Quote(
        text: 'Hargai prosesmu, bahkan ketika kemajuan terasa pelan.',
        author: 'KebiasaanKu'),
    Quote(
        text: 'Satu centang hari ini adalah pengingat bahwa usahamu berarti.',
        author: 'KebiasaanKu'),
  ];
  late Future<_QuoteView> _future;
  late final ApiService _api;
  late final SharedPreferences _prefs;
  int _localIndex = 0;
  Quote? _last;
  @override
  void initState() {
    super.initState();
    _api = context.read<ApiService>();
    _prefs = context.read<SharedPreferences>();
    _future = _load(initial: true);
  }

  Quote? _cache() {
    // Keep old English cache out of UI; only the new Indonesian cache is read.
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return Quote.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  _QuoteView _fallback({required bool initial, required String reason}) {
    final cached = _cache();
    if (initial && cached != null && cached.text.isNotEmpty) {
      _last = cached;
      return _QuoteView(cached, 'Tersimpan offline · $reason');
    }
    var next = _local[_localIndex++ % _local.length];
    if (next.text == _last?.text) next = _local[_localIndex++ % _local.length];
    _last = next;
    return _QuoteView(next, 'Inspirasi lokal · $reason');
  }

  Future<_QuoteView> _load({bool initial = false}) async {
    try {
      final q = await _api.randomQuote();
      if (q == null) {
        return _fallback(
            initial: initial, reason: 'API mengembalikan data kosong');
      }
      final translated = await _api.translateIndonesian(q);
      if (translated == null) {
        return _fallback(initial: initial, reason: 'terjemahan belum tersedia');
      }
      if (translated.text == _last?.text) {
        return _fallback(initial: false, reason: 'kutipan API sama');
      }
      _last = translated;
      try {
        await _prefs.setString(_key, jsonEncode(translated.toJson()));
      } catch (_) {}
      return _QuoteView(translated, 'DummyJSON · terjemahan otomatis MyMemory');
    } catch (_) {
      return _fallback(
          initial: initial, reason: 'koneksi atau API tidak tersedia');
    }
  }

  void _refresh() {
    // setState must be synchronous; assigning Future with an expression body
    // returns a Future and can trigger Flutter's setState assertion.
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    return WarmCard(
        color: p.gold,
        child: FutureBuilder<_QuoteView>(
            future: _future,
            builder: (context, snap) {
              final waiting = snap.connectionState != ConnectionState.done;
              final result = snap.data;
              final q = result?.quote ?? _cache();
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.format_quote_rounded,
                          color: p.accent, size: 19),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text('Inspirasi hari ini',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: p.accent))),
                      IconButton(
                        tooltip:
                            waiting ? 'Sedang memuat' : 'Muat ulang kutipan',
                        onPressed: waiting ? null : _refresh,
                        icon: waiting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: p.accent))
                            : Icon(Icons.refresh, color: p.accent, size: 20),
                      )
                    ]),
                    if (q != null) ...[
                      Text('“${q.text}”',
                          style: TextStyle(
                              fontSize: 14,
                              color: p.ink,
                              fontWeight: FontWeight.bold,
                              height: 1.4)),
                      const SizedBox(height: 6),
                      Text(q.author,
                          style: TextStyle(fontSize: 11, color: p.muted)),
                    ],
                    const SizedBox(height: 5),
                    Text(
                        waiting
                            ? 'Memuat inspirasi baru…'
                            : result?.status ??
                                'Kutipan belum tersedia. Coba lagi.',
                        style: TextStyle(color: p.muted, fontSize: 11)),
                  ]);
            }));
  }
}
