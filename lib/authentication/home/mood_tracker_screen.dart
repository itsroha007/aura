import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/date_helpers.dart';

const _purple = Color(0xFF7952B8);

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  final note = TextEditingController();
  int? selected;
  bool loading = true;

  late final today = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('mood')
      .doc(dayId(DateTime.now()));

  static const moods = [
    ('😄', 'Great'),
    ('🙂', 'Good'),
    ('😐', 'Okay'),
    ('😔', 'Sad'),
    ('😴', 'Tired'),
  ];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = (await today.get()).data();
      selected = data?['mood'] as int?;
      note.text = data?['note'] as String? ?? '';
    } catch (e) {
      _say('Could not load: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _save() {
    if (selected == null) {
      _say('Pehle apna mood chunein');
      return;
    }
    FocusScope.of(context).unfocus();
    today
        .set({'mood': selected, 'note': note.text.trim()})
        .then((_) => _say('Mood saved'),
            onError: (e) => _say('could not save: $e'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(
        title: const Text('Mood tracker'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('How are you feeling today?',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (var i = 0; i < moods.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selected = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                width: 2,
                                color: selected == i
                                    ? _purple
                                    : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(moods[i].$1,
                                    style: const TextStyle(fontSize: 34)),
                                Text(moods[i].$2),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: note,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Add a note (optional)...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: _purple,
                      minimumSize: const Size.fromHeight(54)),
                  onPressed: _save,
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('Save mood'),
                ),
              ],
            ),
    );
  }
}