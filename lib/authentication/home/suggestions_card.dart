import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';

const _purple = Color(0xFF5B32A8);
const _ink = Color(0xFF241A45);
const _border = Color(0xFFE6DAF7);

typedef _Doc = DocumentSnapshot<Map<String, dynamic>>;
typedef _Query = QuerySnapshot<Map<String, dynamic>>;
typedef _Tip = ({IconData icon, String text, String screen});

class SuggestionsCard extends StatefulWidget {
  const SuggestionsCard({super.key, required this.onOpen});

  final void Function(String screen) onOpen;

  @override
  State<SuggestionsCard> createState() => _SuggestionsCardState();
}

class _SuggestionsCardState extends State<SuggestionsCard> {
  final _subs = <StreamSubscription<dynamic>>[];
  _Query? habits;
  _Doc? log;
  _Doc? mood;
  _Doc? water;
  _Doc? goal;
  _Doc? sleep;

  @override
  void initState() {
    super.initState();
    final user = HabitService.user;
    final id = dayId(DateTime.now());

    void listen<T>(Stream<T> stream, void Function(T) set) {
      _subs.add(stream.listen(
        (v) {
          if (!mounted) return;
          setState(() => set(v));
        },
        onError: (_) {},
      ));
    }

    listen(user.collection('habits').snapshots(), (v) => habits = v);
    listen(user.collection('habitLogs').doc(id).snapshots(), (v) => log = v);
    listen(user.collection('mood').doc(id).snapshots(), (v) => mood = v);
    listen(user.collection('water').doc(id).snapshots(), (v) => water = v);
    listen(user.collection('water').doc('goal').snapshots(), (v) => goal = v);
    listen(user.collection('sleep').doc(id).snapshots(), (v) => sleep = v);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  List<_Tip>? _tips() {
    final h = habits;
    final l = log;
    final m = mood;
    final w = water;
    final g = goal;
    final s = sleep;
    if (h == null || l == null || m == null || w == null || g == null || s == null) {
      return null;
    }

    final now = DateTime.now();
    final ids = {for (final d in h.docs) d.id};
    final done = List<String>.from(l.data()?['done'] ?? [])
        .where(ids.contains)
        .length;
    final pending = ids.length - done;
    final glasses = (w.data()?['glasses'] as num?)?.toInt() ?? 0;
    final goalN = (g.data()?['goal'] as num?)?.toInt() ?? 8;
    final moodV = m.data()?['mood'];
    final sleepMin = (s.data()?['minutes'] as num?)?.toInt();

    final tips = <_Tip>[];

    if (moodV is num && moodV >= 3) {
      tips.add((
        icon: Icons.self_improvement,
        text: 'Feeling low? Try a one-minute breathing session.',
        screen: 'Breathe',
      ));
    }

    if (ids.isEmpty) {
      tips.add((
        icon: Icons.add_task_rounded,
        text: 'Add your first habit with the + button.',
        screen: 'Habit Tracker',
      ));
    } else if (pending > 0) {
      tips.add((
        icon: Icons.checklist_rounded,
        text:
            '$pending ${pending == 1 ? 'habit' : 'habits'} left today. Pick one and finish it.',
        screen: 'Habit Tracker',
      ));
    }

    if (glasses < goalN) {
      final left = goalN - glasses;
      tips.add((
        icon: Icons.water_drop_outlined,
        text: glasses * 2 < goalN
            ? 'Drink a glass of water now. You are at $glasses of $goalN.'
            : '$left more ${left == 1 ? 'glass' : 'glasses'} to reach your water goal.',
        screen: 'Water',
      ));
    }

    if (sleepMin == null && now.hour < 14) {
      tips.add((
        icon: Icons.nightlight_outlined,
        text: 'Log how long you slept last night.',
        screen: 'Sleep',
      ));
    } else if (sleepMin != null && sleepMin < 360) {
      tips.add((
        icon: Icons.nightlight_outlined,
        text: 'You slept under 6 hours. Try to go to bed earlier tonight.',
        screen: 'Sleep',
      ));
    }

    if (moodV is! num) {
      tips.add((
        icon: Icons.sentiment_satisfied_alt,
        text: 'Log how you feel today.',
        screen: 'Mood',
      ));
    }

    if (tips.isEmpty) {
      tips.add((
        icon: Icons.celebration_outlined,
        text: 'Great job! You are on track today.',
        screen: '',
      ));
    }

    return tips.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tips = _tips();
    if (tips == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: _purple, size: 20),
              SizedBox(width: 8),
              Text(
                'Suggestions for you',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: _ink, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final t in tips)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: t.screen.isEmpty ? null : () => widget.onOpen(t.screen),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(t.icon, color: _purple, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(t.text,
                          style: const TextStyle(color: _ink, height: 1.3)),
                    ),
                    if (t.screen.isNotEmpty)
                      const Icon(Icons.chevron_right, color: Colors.black38),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}