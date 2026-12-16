import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';
import '../../utils/habit_style.dart';
import 'add_habit_screen.dart';
import 'habit_details_screen.dart';

const _purple = Color(0xFF7952B8);
const _border = Color(0xFFE6DAF7);

typedef Item = ({String id, String name, String detail, int icon, int color});

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  late final habitStream = HabitService.habits.orderBy('created').snapshots();
  late final logStream =
      HabitService.user.collection('habitLogs').snapshots();
  int tab = 0;

  @override
  void initState() {
    super.initState();
    HabitService.ensureSeeded();
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add() async {
    final habit = await Navigator.push<HabitDraft>(
      context,
      MaterialPageRoute(builder: (_) => const AddHabitScreen()),
    );
    if (habit == null) return;
    HabitService.add(habit)
        .then((_) {}, onError: (e) => _say('could not save: $e'));
  }

  Future<void> _delete(Item h) async {
    final ok = await confirmDeleteHabit(context, h.name);
    if (!ok) return;
    HabitService.delete(h.id)
        .catchError((e) => _say('could not delete: $e'));
  }

  void _toggle(String id, bool checked) {
    HabitService.user
        .collection('habitLogs')
        .doc(dayId(DateTime.now()))
        .set({
      'done': checked
          ? FieldValue.arrayRemove([id])
          : FieldValue.arrayUnion([id]),
    }, SetOptions(merge: true)).catchError((e) => _say('could not save: $e'));
  }

  void _openDetails(Item h) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HabitDetailsScreen(id: h.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Habit tracker'), centerTitle: true),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: habitStream,
        builder: (context, habits) =>
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: logStream,
          builder: (context, logs) {
            if (habits.hasError || logs.hasError) {
              return Center(
                  child: Text('Error: ${habits.error ?? logs.error}'));
            }
            if (!habits.hasData || !logs.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = <Item>[
              for (final d in habits.data!.docs)
                (
                  id: d.id,
                  name: d['name'] as String,
                  detail: d['detail'] as String,
                  icon: (d['icon'] as num).toInt(),
                  color: (d['color'] as num).toInt(),
                ),
            ];
            final records = {
              for (final d in logs.data!.docs)
                d.id: List<String>.from(d.data()['done'] ?? []),
            };
            return _content(items, records);
          },
        ),
      ),
    );
  }

  Widget _content(List<Item> items, Map<String, List<String>> records) {
    const tabs = ['Today', 'This week', 'This month'];
    final now = DateTime.now();
    final active = {for (final h in items) h.id};
    final done = (records[dayId(now)] ?? []).where(active.contains).toList();
    bool has(DateTime d) => (records[dayId(d)] ?? []).any(active.contains);

    var streak = 0;
    var day = has(now) ? now : dayShift(now, -1);
    while (has(day)) {
      streak++;
      day = dayShift(day, -1);
    }

    final span = tab == 1 ? now.weekday : now.day;
    int count(String id) {
      var n = 0;
      for (var i = 0; i < span; i++) {
        if (records[dayId(dayShift(now, -i))]?.contains(id) ?? false) n++;
      }
      return n;
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < tabs.length; i++)
              ChoiceChip(
                label: Text(tabs[i]),
                selected: tab == i,
                onSelected: (_) => setState(() => tab = i),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('No habit yet. Tap + to add a new habit',
                textAlign: TextAlign.center),
          )
        else if (tab == 0)
          for (final h in items) _habit(h, done.contains(h.id))
        else
          for (final h in items) _progress(h, count(h.id), span),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: _purple,
              minimumSize: const Size.fromHeight(54)),
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: const Text('Add new habit'),
        ),
        const SizedBox(height: 14),
        Card(
          color: const Color(0xFFFFF0E5),
          child: ListTile(
            leading: const Icon(Icons.local_fire_department_outlined,
                color: Color(0xFFE8751A), size: 40),
            title: const Text('Your streak'),
            subtitle: Text('$streak days in a row'),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Habit delete karne ke liye usay dabaye rakhein.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black45)),
      ],
    );
  }

  ShapeBorder get _shape => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _border),
      );

  Widget _habit(Item h, bool checked) {
    final color = colorAt(h.color);
    return Card(
      color: Colors.white,
      shape: _shape,
      child: ListTile(
        onTap: () => _openDetails(h),
        onLongPress: () => _delete(h),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(45),
          child: Icon(iconAt(h.icon), color: color),
        ),
        title: Text(h.name),
        subtitle: Text(h.detail),
        trailing: Checkbox(
          value: checked,
          activeColor: const Color(0xFF4CAF7D),
          onChanged: (_) => _toggle(h.id, checked),
        ),
      ),
    );
  }

  Widget _progress(Item h, int n, int span) {
    final color = colorAt(h.color);
    return Card(
      color: Colors.white,
      shape: _shape,
      child: ListTile(
        onTap: () => _openDetails(h),
        onLongPress: () => _delete(h),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(45),
          child: Icon(iconAt(h.icon), color: color),
        ),
        title: Text(h.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: LinearProgressIndicator(
            value: n / span,
            minHeight: 8,
            color: color,
            backgroundColor: color.withAlpha(40),
          ),
        ),
        trailing: Text('$n/$span'),
      ),
    );
  }
}