import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import 'notifications_screen.dart';

const _purple = Color(0xFF7952B8);

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onChangePassword,
    required this.onLogout,
  });

  final VoidCallback onChangePassword;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final goalRef = HabitService.user.collection('water').doc('goal');

    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _title('Daily goals'),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: goalRef.snapshots(),
            builder: (context, snap) {
              final goal =
                  (snap.data?.data()?['goal'] as num?)?.toInt() ?? 8;
              void setGoal(int n) =>
                  goalRef.set({'goal': n}, SetOptions(merge: true));
              return Card(
                color: Colors.white,
                child: ListTile(
                  leading:
                      const Icon(Icons.water_drop_outlined, color: _purple),
                  title: const Text('Water goal'),
                  subtitle: Text('$goal glasses per day'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: goal > 1 ? () => setGoal(goal - 1) : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: goal < 20 ? () => setGoal(goal + 1) : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _title('Reminders'),
          _row(
            context,
            Icons.notifications_none_rounded,
            'Notifications',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _title('Account'),
          _row(context, Icons.lock_outline, 'Change password',
              onChangePassword),
          _row(context, Icons.logout, 'Log out', onLogout, danger: true),
          const SizedBox(height: 16),
          _title('About'),
          _row(
            context,
            Icons.info_outline,
            'About Aura',
            () => showAboutDialog(
              context: context,
              applicationName: 'Aura',
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(Icons.spa_rounded,
                  color: _purple, size: 36),
              children: const [
                Text('Your wellness companion: habits, mood, water aur sleep.'),
                SizedBox(height: 8),
                Text('Weather: Open-Meteo\nQuotes: ZenQuotes.io'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      );

  Widget _row(BuildContext context, IconData icon, String label,
          VoidCallback onTap,
          {bool danger = false}) =>
      Card(
        color: Colors.white,
        child: ListTile(
          leading: Icon(icon, color: danger ? Colors.red : _purple),
          title: Text(label, style: TextStyle(color: danger ? Colors.red : null)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}