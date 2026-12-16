import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';
import '../../utils/habit_style.dart';
import 'add_habit_screen.dart';

class HabitDetailsScreen extends StatefulWidget {
  const HabitDetailsScreen({super.key, required this.id});

  final String id;

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  late final habitStream = HabitService.habits.doc(widget.id).snapshots();
  late final logStream =
      HabitService.user.collection('habitLogs').snapshots();

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _edit(HabitDraft current) async {
    final result = await Navigator.push<HabitDraft>(
      context,
      MaterialPageRoute(builder: (_) => AddHabitScreen(initial: current)),
    );
    if (result == null) return;
    HabitService.update(widget.id, result)
        .catchError((e) => _say('Could not save: $e'));
  }

  Future<void> _delete(String name) async {
    final ok = await confirmDeleteHabit(context, name);
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    HabitService.delete(widget.id)
        .catchError((e) => _say('could not delete: $e'));
    nav.pop();
  }

  Widget _stat(int value, String label) => Expanded(
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Text('$value',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w700)),
              Text(label),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Habit details'), centerTitle: true),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: habitStream,
        builder: (context, habitSnap) =>
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: logStream,
          builder: (context, logSnap) {
            if (habitSnap.hasError || logSnap.hasError) {
              return Center(
                  child: Text('Error: ${habitSnap.error ?? logSnap.error}'));
            }
            if (!habitSnap.hasData || !logSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = habitSnap.data!.data();
            if (data == null) {
              return const Center(child: Text('This habit no longer exsist.'));
            }
            final HabitDraft habit = (
              name: data['name'] as String,
              detail: data['detail'] as String,
              icon: (data['icon'] as num).toInt(),
              color: (data['color'] as num).toInt(),
            );
            final dates = {
              for (final d in logSnap.data!.docs)
                if ((d.data()['done'] as List?)?.contains(widget.id) ?? false)
                  d.id,
            };
            return _content(habit, dates);
          },
        ),
      ),
    );
  }

  Widget _content(HabitDraft habit, Set<String> dates) {
    final color = colorAt(habit.color);
    final now = DateTime.now();

    var streak = 0;
    var day = dates.contains(dayId(now)) ? now : dayShift(now, -1);
    while (dates.contains(dayId(day))) {
      streak++;
      day = dayShift(day, -1);
    }

    final monday = dayShift(now, 1 - now.weekday);
    final week = [
      for (var i = 0; i < 7; i++) dates.contains(dayId(dayShift(monday, i))),
    ];
    final progress = week.where((x) => x).length / 7;
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: color.withAlpha(50),
          child: Icon(iconAt(habit.icon), size: 44, color: color),
        ),
        const SizedBox(height: 10),
        Text(habit.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        Text(habit.detail, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Row(children: [
          _stat(dates.length, 'Total days'),
          _stat(streak, 'Current streak'),
        ]),
        const SizedBox(height: 16),
        Text('Weekly progress: ${(progress * 100).round()}%'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 10,
          color: color,
          backgroundColor: color.withAlpha(45),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(children: [
                  Container(
                    height: week[i] ? 80 : 6,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    color: week[i] ? color : color.withAlpha(45),
                  ),
                  Text(names[i]),
                ]),
              ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.tonalIcon(
          onPressed: () => _edit(habit),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit habit'),
        ),
        TextButton.icon(
          onPressed: () => _delete(habit.name),
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          label: const Text('Delete habit',
              style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}