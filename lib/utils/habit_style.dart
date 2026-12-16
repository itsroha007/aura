import 'package:flutter/material.dart';

typedef HabitDraft = ({String name, String detail, int icon, int color});

const habitIcons = [
  Icons.fitness_center,
  Icons.menu_book_outlined,
  Icons.eco_outlined,
  Icons.favorite_border,
  Icons.directions_run,
  Icons.local_florist_outlined,
  Icons.water_drop_outlined,
];

const habitColors = [
  Color(0xFF7952B8),
  Color(0xFFF2A33A),
  Color(0xFFF5C542),
  Color(0xFF4CAF7D),
  Color(0xFF2BA6A0),
  Color(0xFFE85D8A),
];

IconData iconAt(int i) => habitIcons[i % habitIcons.length];
Color colorAt(int i) => habitColors[i % habitColors.length];

Future<bool> confirmDeleteHabit(BuildContext context, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Delete habit?'),
      content: Text('"$name" list se hat jayegi.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete')),
      ],
    ),
  );
  return ok ?? false;
}