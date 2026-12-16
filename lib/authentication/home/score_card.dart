import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/date_helpers.dart';

class ScoreCard extends StatefulWidget {
  const ScoreCard({super.key});

  @override
  State<ScoreCard> createState() => _ScoreCardState();
}

class _ScoreCardState extends State<ScoreCard> {
  final subs = <StreamSubscription>[];
  bool mood = false;
  int glasses = 0;
  int goal = 8;
  int sleep = 0;
  List<String> doneIds = [];
  Set<String> habitIds = {};

  @override
  void initState() {
    super.initState();
    final user = FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid);
    final today = dayId(DateTime.now());

    void watch(String folder, String id,
        void Function(Map<String, dynamic>? data) apply) {
      subs.add(user.collection(folder).doc(id).snapshots().listen(
          (d) => setState(() => apply(d.data())),
          onError: (e) => debugPrint('$e')));
    }

    watch('mood', today, (d) => mood = d != null);
    watch('water', today,
        (d) => glasses = (d?['glasses'] as num?)?.toInt() ?? 0);
    watch('water', 'goal', (d) => goal = (d?['goal'] as num?)?.toInt() ?? 8);
    watch('sleep', today,
        (d) => sleep = (d?['minutes'] as num?)?.toInt() ?? 0);
    watch('habitLogs', today,
        (d) => doneIds = List<String>.from((d?['done'] as List?) ?? []));
    subs.add(user.collection('habits').snapshots().listen(
        (q) => setState(() => habitIds = q.docs.map((d) => d.id).toSet()),
        onError: (e) => debugPrint('$e')));
  }

  @override
  void dispose() {
    for (final s in subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = doneIds.where(habitIds.contains).length;
    final habitPart =
        habitIds.isEmpty ? 0.0 : (done / habitIds.length).clamp(0.0, 1.0);
    final points = (mood ? 20 : 0) +
        25 * (glasses / goal).clamp(0, 1) +
        25 * (sleep / 480).clamp(0, 1) +
        30 * habitPart;
    final score = points.round();

    return Card(
      color: const Color(0xFFEDE4FB),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const Icon(Icons.auto_awesome,
            color: Color(0xFF5B32A8), size: 36),
        title: const Text("Today's wellness score"),
        subtitle: LinearProgressIndicator(value: score / 100, minHeight: 8),
        trailing: Text('$score',
            style:
                const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
      ),
    );
  }
}