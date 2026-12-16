import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/change_password_screen.dart';
import '../auth/login_screen.dart';
import 'habit_tracker_screen.dart';
import 'habits_card.dart';
import 'mood_tracker_screen.dart';
import 'water_intake_screen.dart';
import 'score_card.dart';
import 'sleep_tracker_screen.dart';
import 'weather_card.dart';
import '../../services/habit_service.dart';
import '../../utils/habit_style.dart';
import 'add_habit_screen.dart';
import 'calendar_screen.dart';
import 'insights_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'quote_card.dart';
import 'breathing_screen.dart';
import 'motivation_screen.dart';
import 'suggestions_card.dart';

const _purple = Color(0xFF5B32A8);
const _ink = Color(0xFF241A45);
const _bg = Color(0xFFF7F1FD);
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _name {
    final name = FirebaseAuth.instance.currentUser?.displayName?.trim();
    return (name == null || name.isEmpty) ? 'Friend' : name;
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
  Future<void> _addHabit(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final habit = await Navigator.push<HabitDraft>(
      context,
      MaterialPageRoute(builder: (_) => const AddHabitScreen()),
    );
    if (habit == null) return;
    HabitService.add(habit).then(
      (_) => messenger
          .showSnackBar(const SnackBar(content: Text('Habit added'))),
      onError: (e) =>
          messenger.showSnackBar(SnackBar(content: Text('could not save: $e'))),
    );
  }

  void _soon(BuildContext context, String screen) {
    if (screen == 'Sleep') {
      _open(context, const SleepTrackerScreen());
    } else if (screen == 'Water') {
      _open(context, const WaterIntakeScreen());
    } else if (screen == 'Mood') {
      _open(context, const MoodTrackerScreen());
    } else if (screen == 'Habits' ||
        screen == 'Habit Tracker' ||
        screen == 'Add Habit') {
      _open(context, const HabitTrackerScreen());
      } else if (screen == 'Calendar') {
      _open(context, const CalendarScreen());
      } else if (screen == 'Insights') {
      _open(context, const InsightsScreen());
    }  else if (screen == 'Breathe') {
      _open(context, const BreathingScreen());}
      else if (screen == 'Motivation') {
      _open(context, const MotivationScreen());
      }
      else if(screen == 'Notifications'){
      _open(context, const NotificationsScreen());
    }else if (screen == 'Profile') {
      _open(
        context,
        ProfileScreen(
          onChangePassword: () => _open(context, const ChangePasswordScreen()),
          onLogout: () => _logout(context),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$screen screen coming soon')),
      );
    }
  }
  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showProfile(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(email),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Change password'),
              onTap: () {
                Navigator.pop(sheetContext);
                _open(context, const ChangePasswordScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(sheetContext);
                _logout(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _header(context),
            const SizedBox(height: 16),
            const WeatherCard(),
            const SizedBox(height: 14),
           const QuoteCard(),
            const SizedBox(height: 14),
            const ScoreCard(),
            const SizedBox(height: 14),
            SuggestionsCard(onOpen: (screen) => _soon(context, screen)),
            const SizedBox(height: 14),
            HabitsCard(onView: () => _soon(context, 'Habit Tracker')),
            const SizedBox(height: 20),
            const Text(
              'Quick access',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: _ink),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _quick(context, 'Habits', Icons.checklist_rounded,
                    const Color(0xFFE6DDF8), _purple),
                _quick(context, 'Mood', Icons.sentiment_satisfied_alt,
                    const Color(0xFFFFE5DA), const Color(0xFFB4532A)),
                _quick(context, 'Water', Icons.water_drop_outlined,
                    const Color(0xFFDCEBFB), const Color(0xFF1E64B4)),
                _quick(context, 'Sleep', Icons.nightlight_outlined,
                    const Color(0xFFF8CBD6), const Color(0xFF8E2442)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _quick(context, 'Breathe', Icons.self_improvement,
                    const Color(0xFFDDF1E6), const Color(0xFF2E8B57)),
             _quick(context, 'Motivation', Icons.auto_awesome,
                    const Color(0xFFFFF0D6), const Color(0xFFB8741A)),
                const SizedBox(width: 60),
                const SizedBox(width: 60),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _purple,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        tooltip: 'Add habit',
       onPressed: () => _addHabit(context),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        height: 72,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _nav(context, 'Home', Icons.home_rounded, active: true),
            _nav(context, 'Calendar', Icons.calendar_today_outlined),
            const SizedBox(width: 64),
            _nav(context, 'Insights', Icons.bar_chart_rounded),
            _nav(context, 'Profile', Icons.person_outline),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFFF8CBD6),
          child: Text(
            _name.characters.first.toUpperCase(),
            style: const TextStyle(fontSize: 18, color: Color(0xFF8E2442)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting, style: const TextStyle(color: Colors.black54)),
              Text(
                _name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: _ink),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _soon(context, 'Notifications'),
          icon: const Badge(
            child: Icon(Icons.notifications_none_rounded, color: _ink),
          ),
        ),
      ],
    );
  }

  Widget _quick(BuildContext context, String label, IconData icon, Color bg,
      Color fg) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _soon(context, label),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(18)),
            child: Icon(icon, color: fg),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: _ink)),
        ],
      ),
    );
  }

  Widget _nav(BuildContext context, String label, IconData icon,
      {bool active = false}) {
    final color = active ? _purple : Colors.black45;
    return Expanded(
      child: InkWell(
        onTap: active ? null : () => _soon(context, label),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }
}