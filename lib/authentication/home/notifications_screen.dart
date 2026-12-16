import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';

const _purple = Color(0xFF7952B8);

typedef _Item = ({
  String key,
  String title,
  String detail,
  IconData icon,
  String time,
});

const List<_Item> _items = [
  (
    key: 'habits',
    title: 'Habit reminder',
    detail: 'A reminder to complete your daily habits',
    icon: Icons.checklist_rounded,
    time: '08:00',
  ),
  (
    key: 'water',
    title: 'Water reminder',
    detail: 'A reminder to drink water',
    icon: Icons.water_drop_outlined,
    time: '11:00',
  ),
  (
    key: 'mood',
    title: 'Mood check-in',
    detail: 'A reminder to record your mood',
    icon: Icons.sentiment_satisfied_alt,
    time: '20:00',
  ),
  (
    key: 'sleep',
    title: 'Sleep reminder',
    detail: 'A reminder to sleep on time',
    icon: Icons.nightlight_outlined,
    time: '22:30',
  ),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final ref = HabitService.user
      .collection('settings')
      .doc('notifications');

  late final Future<List<({IconData icon, String text})>> alerts =
      _alerts();

  Future<List<({IconData icon, String text})>> _alerts() async {
    final user = HabitService.user;
    final id = dayId(DateTime.now());

    final fHabits = user.collection('habits').get();
    final fLog = user.collection('habitLogs').doc(id).get();
    final fMood = user.collection('mood').doc(id).get();
    final fWater = user.collection('water').doc(id).get();
    final fGoal = user.collection('water').doc('goal').get();
    final fSleep = user.collection('sleep').doc(id).get();

    final habits = await fHabits;
    final log = await fLog;
    final mood = await fMood;
    final water = await fWater;
    final goalDoc = await fGoal;
    final sleep = await fSleep;

    final out = <({IconData icon, String text})>[];

    final ids = {for (final d in habits.docs) d.id};
    final done = List<String>.from(log.data()?['done'] ?? [])
        .where(ids.contains)
        .length;

    final pending = ids.length - done;

    if (pending > 0) {
      out.add((
        icon: Icons.checklist_rounded,
        text: '$pending habits remaining for today',
      ));
    }

    if (!mood.exists) {
      out.add((
        icon: Icons.sentiment_satisfied_alt,
        text: 'You have not recorded your mood today',
      ));
    }

    final glasses =
        (water.data()?['glasses'] as num?)?.toInt() ?? 0;

    final goal =
        (goalDoc.data()?['goal'] as num?)?.toInt() ?? 8;

    if (glasses < goal) {
      out.add((
        icon: Icons.water_drop_outlined,
        text: 'Water: $glasses / $goal glasses consumed',
      ));
    }

    if (!sleep.exists) {
      out.add((
        icon: Icons.nightlight_outlined,
        text: 'You have not recorded your sleep today',
      ));
    }

    return out;
  }

  TimeOfDay _parse(String s) {
    final p = s.split(':');
    return TimeOfDay(
      hour: int.parse(p[0]),
      minute: int.parse(p[1]),
    );
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _save(Map<String, dynamic> data) =>
      ref.set(data, SetOptions(merge: true));

  Future<void> _pickTime(_Item item, String current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parse(current),
    );

    if (picked == null) return;

    await _save({'${item.key}_time': _fmt(picked)});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: ref.snapshots(),
        builder: (context, snap) {
          final s = snap.data?.data() ?? <String, dynamic>{};

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                "Today's Alerts",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              FutureBuilder<List<({IconData icon, String text})>>(
                future: alerts,
                builder: (context, a) {
                  if (a.hasError) {
                    return Text('Error: ${a.error}');
                  }

                  if (!a.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final list = a.data!;

                  if (list.isEmpty) {
                    return const Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: Icon(
                          Icons.celebration_outlined,
                          color: Color(0xFF2E8B57),
                        ),
                        title: Text(
                          'Everything is completed. Great job!',
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (final x in list)
                        Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: Icon(x.icon, color: _purple),
                            title: Text(x.text),
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Reminders',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              for (final item in _items) _reminder(item, s),
            ],
          );
        },
      ),
    );
  }

  Widget _reminder(_Item item, Map<String, dynamic> s) {
    final on = s['${item.key}_on'] as bool? ?? false;
    final time = s['${item.key}_time'] as String? ?? item.time;

    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(item.icon, color: _purple),
        title: Text(item.title),
        subtitle: Text(
          on
              ? 'Daily at ${_parse(time).format(context)} (Tap to change)'
              : item.detail,
        ),
        onTap: on ? () => _pickTime(item, time) : null,
        trailing: Switch(
          value: on,
          activeThumbColor: _purple,
          onChanged: (v) => _save({'${item.key}_on': v}),
        ),
      ),
    );
  }
}