import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

const _purple = Color(0xFF7952B8);

typedef _Quote = ({String text, String author});
const List<_Quote> _local = [
  (text: 'Small steps every day lead to big changes.', author: 'Aura'),
  (text: 'One small task today is a big win tomorrow.', author: 'Aura'),
  (text: 'Be kind to yourself, you are getting better.', author: 'Aura'),
  (text: 'Rest is also part of progress.', author: 'Aura'),
  (text: 'One glass of water, one deep breath, one good deed today.', author: 'Aura'),
  (text: 'You do not have to be perfect, just consistent.', author: 'Aura'),
];

class MotivationScreen extends StatefulWidget {
  const MotivationScreen({super.key});

  @override
  State<MotivationScreen> createState() => _MotivationScreenState();
}

class _MotivationScreenState extends State<MotivationScreen> {
  _Quote? quote;
  bool loading = true;
  bool online = true;

  @override
  void initState() {
    super.initState();
    _fetch('today');
  }

  Future<void> _fetch(String kind) async {
    setState(() => loading = true);
    _Quote? q;
    try {
      final res = await http
          .get(Uri.parse('https://zenquotes.io/api/$kind'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        final m = list.first as Map<String, dynamic>;
        final text = (m['q'] as String).trim();
        if (text.isNotEmpty && !text.contains('Too many requests')) {
          q = (text: text, author: (m['a'] as String).trim());
        }
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      loading = false;
      online = q != null;
      quote = q ?? _local[Random().nextInt(_local.length)];
    });
  }

  Future<void> _copy() async {
    final q = quote;
    if (q == null) return;
    await Clipboard.setData(ClipboardData(text: '"${q.text}" - ${q.author}'));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Quote copied')));
  }

  @override
  Widget build(BuildContext context) {
    final q = quote;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Daily motivation'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB79CE8), _purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: loading || q == null
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.format_quote_rounded,
                              color: Colors.white70, size: 48),
                          const SizedBox(height: 8),
                          Flexible(
                            child: SingleChildScrollView(
                              child: Text(
                                q.text,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('— ${q.author}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 15)),
                          const SizedBox(height: 14),
                          Text(
                            online
                                ? 'Quotes by ZenQuotes.io'
                                : 'Offline quote (no internet connection)',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : _copy,
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _purple),
                    onPressed: loading ? null : () => _fetch('random'),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('new quote'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}