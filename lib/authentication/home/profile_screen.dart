import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/habit_service.dart';
import '../../utils/date_helpers.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
const _purple = Color(0xFF7952B8);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onChangePassword,
    required this.onLogout,
  });

  final VoidCallback onChangePassword;
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<({int streak, int days})> stats = _stats();

  Future<({int streak, int days})> _stats() async {
    final user = HabitService.user;
    final r = await Future.wait([
      user.collection('habits').get(),
      user.collection('habitLogs').get(),
    ]);
    final active = {for (final d in r[0].docs) d.id};
    final doneDays = <String>{};
    for (final d in r[1].docs) {
      final list = List<String>.from(d.data()['done'] ?? []);
      if (list.any(active.contains)) doneDays.add(d.id);
    }
    var day = DateTime.now();
    if (!doneDays.contains(dayId(day))) day = dayShift(day, -1);
    var streak = 0;
    while (doneDays.contains(dayId(day))) {
      streak++;
      day = dayShift(day, -1);
    }
    return (streak: streak, days: doneDays.length);
  }

  Future<void> _edit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (mounted) setState(() {});
  }
  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : (user?.email?.split('@').first ?? 'User');

    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: _purple,
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                    fontSize: 34,
                    color: Colors.white,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          Center(
            child: Text(user?.email ?? '',
                style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(height: 20),
          FutureBuilder<({int streak, int days})>(
            future: stats,
            builder: (context, snap) {
              final s = snap.data;
              return Row(
                children: [
                  _stat('Streak', s == null ? '—' : '${s.streak} day'),
                  _stat('Active days', s == null ? '—' : '${s.days}'),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
         _row(Icons.edit_outlined, 'Edit profile', _edit),
          _row(Icons.notifications_none_rounded, 'Notifications',
              () => _go(const NotificationsScreen())),
          _row(Icons.lock_outline, 'Change password', widget.onChangePassword),
          _row(
            Icons.settings_outlined,
            'Settings',
            () => _go(SettingsScreen(
              onChangePassword: widget.onChangePassword,
              onLogout: widget.onLogout,
            )),
          ),
          _row(Icons.logout, 'Log out', widget.onLogout, danger: true),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _purple)),
                const SizedBox(height: 4),
                Text(label,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),
      );

  Widget _row(IconData icon, String label, VoidCallback onTap,
          {bool danger = false}) =>
      Card(
        color: Colors.white,
        child: ListTile(
          leading: Icon(icon, color: danger ? Colors.red : _purple),
          title: Text(label,
              style: TextStyle(color: danger ? Colors.red : null)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}