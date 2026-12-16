import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/date_helpers.dart';

const _blue = Color(0xFF3B82D9);
const _light = Color(0xFFDCEBFB);

class WaterIntakeScreen extends StatefulWidget {
  const WaterIntakeScreen({super.key});

  @override
  State<WaterIntakeScreen> createState() => _WaterIntakeScreenState();
}

class _WaterIntakeScreenState extends State<WaterIntakeScreen> {
  final water = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('water');

  late final stream = water.snapshots();

  void _write(String id, Map<String, dynamic> data) {
    water.doc(id).set(data).catchError((e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('could not save: $e')));
    });
  }

  Future<void> _editGoal(int goal) async {
    var text = '$goal';
    final value = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Edit water goal'),
        content: TextFormField(
          initialValue: text,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Glasses (1 se 20)'),
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, int.tryParse(text.trim())),
              child: const Text('Save')),
        ],
      ),
    );
    if (value == null || value < 1 || value > 20) return;
    _write('goal', {'goal': value});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Water intake'), centerTitle: true),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          var goal = 8;
          final records = <String, int>{};
          for (final doc in snapshot.data!.docs) {
            if (doc.id == 'goal') {
              goal = (doc.data()['goal'] as num?)?.toInt() ?? 8;
            } else {
              records[doc.id] =
                  (doc.data()['glasses'] as num?)?.toInt() ?? 0;
            }
          }
          return _content(records, goal);
        },
      ),
    );
  }

  Widget _content(Map<String, int> records, int goal) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final glasses = records[dayId(now)] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: (glasses / goal).clamp(0.0, 1.0),
                  strokeWidth: 14,
                  color: _blue,
                  backgroundColor: _light,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.water_drop, color: _blue, size: 36),
                    Text('$glasses / $goal',
                        style: const TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w700)),
                    const Text('glasses'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: _blue,
              minimumSize: const Size.fromHeight(54)),
          onPressed: glasses < goal
              ? () => _write(dayId(now), {'glasses': glasses + 1})
              : null,
          icon: const Icon(Icons.add),
          label: const Text('Add glass'),
        ),
        TextButton(
          onPressed: glasses > 0
              ? () => _write(dayId(now), {'glasses': glasses - 1})
              : null,
          child: const Text('Remove glass'),
        ),
        Text("Today's goal: $goal glasses", textAlign: TextAlign.center),
        TextButton.icon(
          onPressed: () => _editGoal(goal),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit goal'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: 6 +
                            ((records[dayId(DateTime(now.year, now.month,
                                                now.day - now.weekday + 1 + i))] ??
                                            0) /
                                        goal)
                                    .clamp(0.0, 1.0) *
                                96,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        color: i == now.weekday - 1 ? _blue : _light,
                      ),
                      Text(days[i]),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}