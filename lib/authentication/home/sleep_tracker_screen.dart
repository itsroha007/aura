import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/date_helpers.dart';

class SleepTrackerScreen extends StatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  TimeOfDay bed = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay wake = const TimeOfDay(hour: 7, minute: 0);

  late final doc = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('sleep')
      .doc(dayId(DateTime.now()));
 
  int _mins(TimeOfDay t) => t.hour * 60 + t.minute;
  TimeOfDay _time(int m) => TimeOfDay(hour: m ~/ 60, minute: m % 60);
  int get total => (_mins(wake) - _mins(bed) + 1440) % 1440;

  @override
  void initState() {
    super.initState();
    doc.get().then((s) {
      final data = s.data();
      if (data == null || !mounted) return;
      setState(() {
        bed = _time(data['bed'] as int);
        wake = _time(data['wake'] as int);
      });
    }, onError: (e) => _say('could not load: $e'));
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick(bool isBed) async {
    final t = await showTimePicker(
        context: context, initialTime: isBed ? bed : wake);
    if (t == null) return;
    setState(() => isBed ? bed = t : wake = t);
  }

  void _save() {
    doc.set({'bed': _mins(bed), 'wake': _mins(wake), 'minutes': total}).then(
        (_) => _say('Sleep saved'),
        onError: (e) => _say('Could not save: $e'));
  }

  Widget _row(String label, IconData icon, TimeOfDay time, bool isBed) => Card(
        color: Colors.white,
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF8E2442)),
          title: Text(label),
          trailing: Text(time.format(context),
              style: const TextStyle(fontSize: 18)),
          onTap: () => _pick(isBed),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Sleep tracker'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.nightlight_round,
              size: 80, color: Color(0xFF7952B8)),
          const SizedBox(height: 12),
          Text('${total ~/ 60}h ${total % 60}m',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
          const Text('Goal: 8 hours', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          _row('Bedtime', Icons.bedtime_outlined, bed, true),
          _row('Wake-up time', Icons.wb_sunny_outlined, wake, false),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Save sleep')),
        ],
      ),
    );
  }
}