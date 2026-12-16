import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const _purple = Color(0xFF5B32A8);
const _ink = Color(0xFF241A45);
const _border = Color(0xFFE6DAF7);

const _fallback = (
  text: 'Small steps every day lead to big changes.',
  author: 'Aura',
);

({String text, String author})? _cache;
String? _cacheDay;

class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  late final Future<({String text, String author})> quote = _load();

  Future<({String text, String author})> _load() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_cache != null && _cacheDay == today) return _cache!;

    try {
      final res = await http
          .get(Uri.parse('https://zenquotes.io/api/today'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        final q = list.first as Map<String, dynamic>;
        final text = (q['q'] as String).trim();
        final author = (q['a'] as String).trim();
        if (text.isNotEmpty && !text.contains('Too many requests')) {
          _cache = (text: text, author: author);
          _cacheDay = today;
          return _cache!;
        }
      }
    } catch (_) {}
    return _fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: FutureBuilder<({String text, String author})>(
        future: quote,
        builder: (context, snap) {
          final q = snap.data ?? _fallback;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.format_quote_rounded, color: _purple, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.text,
                      style: const TextStyle(
                          fontStyle: FontStyle.italic, color: _ink),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '— ${q.author}',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Quotes by ZenQuotes.io',
                      style: TextStyle(fontSize: 10, color: Colors.black38),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}