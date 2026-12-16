import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';

class HabitsCard extends StatefulWidget {
  const HabitsCard({super.key, required this.onView});

  final VoidCallback onView;

  @override
  State<HabitsCard> createState() => _HabitsCardState();
}

class _HabitsCardState extends State<HabitsCard> {
  late final habits = HabitService.habits.snapshots();
  late final logs = HabitService.user.collection('habitLogs').snapshots();

  @override
  void initState() {
    super.initState();
    HabitService.ensureSeeded();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: habits,
      builder: (context, h) =>
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: logs,
        builder: (context, l) {
          if (h.hasError || l.hasError) {
            return const Text('could not load habits');
          }
          if (!h.hasData || !l.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final ids = h.data!.docs.map((d) => d.id).toSet();
          final today = dayId(DateTime.now());
          var done = 0;
          for (final d in l.data!.docs) {
            if (d.id == today) {
              done = ((d.data()['done'] as List?) ?? [])
                  .where((x) => ids.contains(x))
                  .length;
            }
          }
          final total = ids.length;
          final progress = total == 0 ? 0.0 : done / total;

          return Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          color: const Color(0xFF4CAF7D),
                          backgroundColor: const Color(0xFFE6DAF7),
                        ),
                        Center(
                          child: Text('${(progress * 100).round()}%',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Today's habits",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                        Text('$done of $total completed'),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: widget.onView,
                          child: const Text('View details'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}