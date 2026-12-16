import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';

const _purple = Color(0xFF7952B8);
const _green = Color(0xFF4CAF7D);
const _orange = Color(0xFFF2A33A);
const _red = Color(0xFFE24B4A);

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December',
];
const _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
  'Sunday',
];
const _moods = ['😄', '🙂', '😐', '😔', '😴'];
const _moodNames = ['Great', 'Good', 'Okay', 'Sad', 'Tired'];

typedef _Summary = ({int? mood, int glasses, int goal, int? sleep});

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final habitStream = HabitService.habits.snapshots();
  late final logStream =
      HabitService.user.collection('habitLogs').snapshots();

  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime selected = DateTime.now();
  late Future<_Summary> summary = _summary(selected);

  Future<_Summary> _summary(DateTime d) async {
    final user = HabitService.user;
    final id = dayId(d);
    final r = await Future.wait([
      user.collection('mood').doc(id).get(),
      user.collection('water').doc(id).get(),
      user.collection('water').doc('goal').get(),
      user.collection('sleep').doc(id).get(),
    ]);
    return (
      mood: (r[0].data()?['mood'] as num?)?.toInt(),
      glasses: (r[1].data()?['glasses'] as num?)?.toInt() ?? 0,
      goal: (r[2].data()?['goal'] as num?)?.toInt() ?? 8,
      sleep: (r[3].data()?['minutes'] as num?)?.toInt(),
    );
  }

  void _select(DateTime d) {
    setState(() {
      selected = d;
      summary = _summary(d);
    });
  }

  void _shift(int n) {
    setState(() => month = DateTime(month.year, month.month + n));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Calendar'), centerTitle: true),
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
            final active = {for (final d in habits.data!.docs) d.id};
            final records = {
              for (final d in logs.data!.docs)
                d.id: List<String>.from(d.data()['done'] ?? []),
            };
            return _content(active, records);
          },
        ),
      ),
    );
  }

  Widget _content(Set<String> active, Map<String, List<String>> records) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final logDates =
        records.keys.map(parseDayId).whereType<DateTime>().toList()..sort();
    final firstLog = logDates.isEmpty ? null : logDates.first;

    final first = DateTime(month.year, month.month, 1);
    final leading = first.weekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    final selDone =
        (records[dayId(selected)] ?? []).where(active.contains).length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        '${_months[month.month - 1]} ${month.year}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final w in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                      Expanded(
                        child: Center(
                          child: Text(w,
                              style: const TextStyle(
                                  color: Colors.black45, fontSize: 12)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                for (var r = 0; r < cells.length ~/ 7; r++)
                  Row(
                    children: [
                      for (var c = 0; c < 7; c++)
                        Expanded(
                          child: _cell(cells[r * 7 + c], active, records,
                              today, firstLog),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legend(_green, 'All done'),
            const SizedBox(width: 14),
            _legend(_orange, 'Some'),
            const SizedBox(width: 14),
            _legend(_red, 'Missed'),
          ],
        ),
        const SizedBox(height: 14),
        FutureBuilder<_Summary>(
          future: summary,
          builder: (context, snap) {
            final s = snap.data;
            final m = s?.mood;
            final sl = s?.sleep;
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_weekdays[selected.weekday - 1]}, '
                      '${selected.day} ${_months[selected.month - 1]}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _tile(
                            Icons.checklist_rounded,
                            '$selDone/${active.length}',
                            'Habits',
                            const Color(0xFFDDF3E6),
                            const Color(0xFF1F6B43)),
                        _tile(
                            Icons.mood,
                            s == null || m == null ? '—' : _moods[m],
                            s == null || m == null ? 'Mood' : _moodNames[m],
                            const Color(0xFFFFE6DC),
                            const Color(0xFF8A3B1E)),
                        _tile(
                            Icons.water_drop_outlined,
                            s == null ? '—' : '${s.glasses}/${s.goal}',
                            'Water',
                            const Color(0xFFDCEBFB),
                            const Color(0xFF124F8F)),
                        _tile(
                            Icons.nightlight_outlined,
                            sl == null ? '—' : '${sl ~/ 60}h ${sl % 60}m',
                            'Sleep',
                            const Color(0xFFF8D9E1),
                            const Color(0xFF7A2540)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _cell(DateTime? day, Set<String> active,
      Map<String, List<String>> records, DateTime today, DateTime? firstLog) {
    if (day == null) return const SizedBox(height: 46);
    final done = (records[dayId(day)] ?? []).where(active.contains).length;

    Color? dot;
    if (active.isNotEmpty && done >= active.length) {
      dot = _green;
    } else if (done > 0) {
      dot = _orange;
    } else if (!day.isAfter(today) &&
        firstLog != null &&
        !day.isBefore(firstLog)) {
      dot = _red;
    }

    final sel = dayId(day) == dayId(selected);
    final isToday = dayId(day) == dayId(today);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _select(day),
      child: Container(
        height: 46,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: sel ? _purple : null,
          borderRadius: BorderRadius.circular(12),
          border: isToday && !sel ? Border.all(color: _purple) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                  color: sel ? Colors.white : const Color(0xFF241A45)),
            ),
            const SizedBox(height: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(Color color, String text) => Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(text,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      );

  Widget _tile(IconData icon, String value, String label, Color bg, Color fg) =>
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(14)),
          child: Column(
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(height: 4),
              Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: fg, fontSize: 14)),
              Text(label, style: TextStyle(fontSize: 11, color: fg)),
            ],
          ),
        ),
      );
}