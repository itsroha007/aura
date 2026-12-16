// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';

const _purple = Color(0xFF7952B8);
const _moods = ['Great', 'Good', 'Okay', 'Sad', 'Tired'];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _Data {
  _Data({
    required this.active,
    required this.logs,
    required this.mood,
    required this.water,
    required this.sleep,
    required this.goal,
  });

  final Set<String> active;
  final Map<String, List<String>> logs;
  final Map<String, int> mood;
  final Map<String, int> water;
  final Map<String, int> sleep;
  final int goal;
}

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int tab = 0;
  late final Future<_Data> data = _load();

  Future<_Data> _load() async {
    final user = HabitService.user;
    final r = await Future.wait([
      user.collection('habits').get(),
      user.collection('habitLogs').get(),
      user.collection('mood').get(),
      user.collection('water').get(),
      user.collection('sleep').get(),
    ]);

    var goal = 8;
    final water = <String, int>{};
    for (final d in r[3].docs) {
      if (d.id == 'goal') {
        goal = (d.data()['goal'] as num?)?.toInt() ?? 8;
      } else {
        water[d.id] = (d.data()['glasses'] as num?)?.toInt() ?? 0;
      }
    }

    return _Data(
      active: {for (final d in r[0].docs) d.id},
      logs: {
        for (final d in r[1].docs)
          d.id: List<String>.from(d.data()['done'] ?? []),
      },
      mood: {
        for (final d in r[2].docs)
          if (d.data()['mood'] is num) d.id: (d.data()['mood'] as num).toInt(),
      },
      water: water,
      sleep: {
        for (final d in r[4].docs)
          if (d.data()['minutes'] is num)
            d.id: (d.data()['minutes'] as num).toInt(),
      },
      goal: goal,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Insights'), centerTitle: true),
      body: FutureBuilder<_Data>(
        future: data,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _content(snap.data!);
        },
      ),
    );
  }

  Widget _content(_Data d) {
    final now = DateTime.now();
    final span = tab == 0 ? 7 : 30;
    final days = [for (var i = span - 1; i >= 0; i--) dayShift(now, -i)];

    double habitPct(DateTime day) {
      if (d.active.isEmpty) return 0;
      final done =
          (d.logs[dayId(day)] ?? []).where(d.active.contains).length;
      return (done / d.active.length).clamp(0.0, 1.0);
    }

    final pcts = [for (final day in days) habitPct(day)];
    final habitsAvg = pcts.fold<double>(0, (a, b) => a + b) / span;

    final moodVals = [
      for (final day in days)
        if (d.mood[dayId(day)] != null) d.mood[dayId(day)]!,
    ];
    final moodScores = [for (final m in moodVals) 5 - m];
    final avgMood = moodVals.isEmpty
        ? null
        : _moods[(moodVals.fold<int>(0, (a, b) => a + b) / moodVals.length)
            .round()
            .clamp(0, 4)];

    final waterVals = [
      for (final day in days)
        if (d.water[dayId(day)] != null) d.water[dayId(day)]!,
    ];
    final avgWater = waterVals.isEmpty
        ? null
        : waterVals.fold<int>(0, (a, b) => a + b) / waterVals.length;

    final sleepVals = [
      for (final day in days)
        if (d.sleep[dayId(day)] != null) d.sleep[dayId(day)]!,
    ];
    final avgSleep = sleepVals.isEmpty
        ? null
        : sleepVals.fold<int>(0, (a, b) => a + b) / sleepVals.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('This week'),
              selected: tab == 0,
              onSelected: (_) => setState(() => tab = 0),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('This month'),
              selected: tab == 1,
              onSelected: (_) => setState(() => tab = 1),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(tab == 0 ? 'Last 7 days' : 'Last 30 days',
              style: const TextStyle(fontSize: 12, color: Colors.black45)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _stat('Habits done', '${(habitsAvg * 100).round()}%',
                const Color(0xFF2E8B57)),
            _stat('Average mood', avgMood ?? '—', const Color(0xFFB4532A)),
          ],
        ),
        Row(
          children: [
            _stat(
                'Water per day',
                avgWater == null ? '—' : avgWater.toStringAsFixed(1),
                const Color(0xFF185FA5)),
            _stat(
                'Sleep per night',
                avgSleep == null
                    ? '—'
                    : '${(avgSleep / 60).toStringAsFixed(1)}h',
                const Color(0xFF8E2442)),
          ],
        ),
        const SizedBox(height: 8),
        _card(
          'Habits completed',
          _bars(
            days,
            [for (final p in pcts) p],
            _purple,
            highlightLast: true,
          ),
        ),
        _card(
          'Water (glasses)',
          _bars(
            days,
            [
              for (final day in days)
                ((d.water[dayId(day)] ?? 0) / d.goal).clamp(0.0, 1.0),
            ],
            const Color(0xFF3B82D9),
          ),
        ),
        _card(
          'Mood trend',
          moodScores.length < 2
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('Log your mood on at least 2 days to see a trend.',
                        style: TextStyle(color: Colors.black45)),
                  ),
                )
              : SizedBox(
                  height: 90,
                  child: CustomPaint(
                    size: const Size(double.infinity, 90),
                    painter: _LinePainter([
                      for (final day in days)
                        if (d.mood[dayId(day)] != null)
                         (5 - d.mood[dayId(day)]!).toDouble(),
                    ]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value, Color color) => Expanded(
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(value,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ),
        ),
      );

  Widget _card(String title, Widget child) => Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      );

  Widget _bars(List<DateTime> days, List<double> values, Color color,
      {bool highlightLast = false}) {
    final weekly = days.length <= 7;
    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 4 + values[i] * 70,
                    margin: EdgeInsets.symmetric(horizontal: weekly ? 4 : 1),
                    decoration: BoxDecoration(
                      color: color.withAlpha(
                          highlightLast && i == days.length - 1 ? 255 : 130),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  if (weekly)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(_weekdays[days[i].weekday - 1],
                          style: const TextStyle(
                              fontSize: 10, color: Colors.black45)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const pad = 8.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          pad + w * i / (values.length - 1),
          pad + h * (1 - (values[i] - 1) / 4),
        ),
    ];

    final line = Paint()
      ..color = _purple
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, line);

    final dot = Paint()..color = _purple;
    for (final p in points) {
      canvas.drawCircle(p, 3.5, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.values != values;
}