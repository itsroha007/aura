import 'package:flutter/material.dart';
import '../../utils/habit_style.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.initial});

  final HabitDraft? initial;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  late final name = TextEditingController(text: widget.initial?.name ?? '');
  late final detail =
      TextEditingController(text: widget.initial?.detail ?? '');
  late int icon = widget.initial?.icon ?? 0;
  late int color = widget.initial?.color ?? 0;

  bool get editing => widget.initial != null;

  @override
  void dispose() {
    name.dispose();
    detail.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
        context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
    if (picked != null && mounted) {
      setState(() => detail.text = picked.format(context));
    }
  }

  void _save() {
    final text = name.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a habit name')));
      return;
    }
    final d = detail.text.trim();
    Navigator.pop<HabitDraft>(context, (
      name: text,
      detail: d.isEmpty ? 'Daily' : d,
      icon: icon,
      color: color,
    ));
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final picked = colorAt(color);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(
        title: Text(editing ? 'Edit habit' : 'Add new habit'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: picked.withAlpha(60),
              child: Icon(iconAt(icon), size: 44, color: picked),
            ),
          ),
          _label('Habit name'),
          TextField(
            controller: name,
            decoration: const InputDecoration(
              hintText: 'e.g. Exercise',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),
          _label('Select icon'),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (var i = 0; i < habitIcons.length; i++)
                IconButton.filledTonal(
                  isSelected: icon == i,
                  iconSize: 30,
                  style: IconButton.styleFrom(
                    side: icon == i ? BorderSide(color: picked, width: 2) : null,
                  ),
                  onPressed: () => setState(() => icon = i),
                  icon: Icon(habitIcons[i]),
                ),
            ],
          ),
          _label('Time / detail'),
          TextField(
            controller: detail,
            decoration: InputDecoration(
              hintText: 'e.g. 8:00 AM ya 30 min',
              filled: true,
              fillColor: Colors.white,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Time chunein',
                icon: const Icon(Icons.access_time),
                onPressed: _pickTime,
              ),
            ),
          ),
          _label('Pick colour'),
          Wrap(
            spacing: 10,
            children: [
              for (var i = 0; i < habitColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => color = i),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: habitColors[i],
                    child: color == i
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: habitColors[0],
                minimumSize: const Size.fromHeight(54)),
            onPressed: _save,
            child: Text(editing ? 'Save changes' : 'Save habit'),
          ),
        ],
      ),
    );
  }
}