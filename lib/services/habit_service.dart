import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../utils/habit_style.dart';

class HabitService {
  static DocumentReference<Map<String, dynamic>> get user =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid);

  static CollectionReference<Map<String, dynamic>> get habits =>
      user.collection('habits');

  static const defaults = <(String, String, String, int, int)>[
    ('exercise', 'Exercise', '30 min', 4, 3),
    ('read', 'Read book', '20 min', 1, 1),
    ('meditate', 'Meditate', '10 min', 5, 0),
    ('water', 'Drink water', '8 glasses', 6, 4),
  ];

  static Future<void>? _seeding;

  static Future<void> ensureSeeded() {
    return _seeding ??= _seed().catchError((e) {
      _seeding = null;
      debugPrint('Habit seed: $e');
    });
  }

  static Future<void> _seed() async {
    final flag = user.collection('settings').doc('preferences');
    final snap = await flag.get();
    if (snap.data()?['habitsSeeded'] == true) return;

    final edits = await user.collection('habitEdits').get();
    final changed = {for (final d in edits.docs) d.id: d.data()};

    final batch = FirebaseFirestore.instance.batch();
    for (var i = 0; i < defaults.length; i++) {
      final h = defaults[i];
      final e = changed[h.$1];
      batch.set(habits.doc(h.$1), {
        'name': e?['name'] ?? h.$2,
        'detail': e?['detail'] ?? h.$3,
        'icon': h.$4,
        'color': h.$5,
        'created': Timestamp.fromMillisecondsSinceEpoch(i * 1000),
      });
    }
    batch.set(flag, {'habitsSeeded': true}, SetOptions(merge: true));
    await batch.commit();
  }

  static Future<void> add(HabitDraft h) => habits.add({
        'name': h.name,
        'detail': h.detail,
        'icon': h.icon,
        'color': h.color,
        'created': Timestamp.now(),
      });

  static Future<void> update(String id, HabitDraft h) =>
      habits.doc(id).update({
        'name': h.name,
        'detail': h.detail,
        'icon': h.icon,
        'color': h.color,
      });

  static Future<void> delete(String id) => habits.doc(id).delete();
}