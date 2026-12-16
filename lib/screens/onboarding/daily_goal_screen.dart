import 'package:flutter/material.dart';
import 'mood_screen.dart';
import '../../theme/app_theme.dart';

class DailyGoalScreen extends StatefulWidget {
  const DailyGoalScreen({super.key});

  @override
  State<DailyGoalScreen> createState() => _DailyGoalScreenState();
}

class _DailyGoalScreenState extends State<DailyGoalScreen> {
  final List<String> _goals = [
    '3 habits a day',
    '5 habits a day',
    '8 habits a day',
    '10 habits a day',
  ];
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEBDDF7),
              Color(0xFFF8E4ED),
              Color(0xFFFFD8D9),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.purple, width: 5),
                borderRadius: BorderRadius.circular(48),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(42),
                child: Container(
                  color: const Color(0xFFE7DDF8),
                  child: Stack(
                    children: [
                      // Background decoration
                      Positioned(
                        top: -40,
                        right: -40,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: const BoxDecoration(
                            color: Color(0x99CDBEF0),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 120,
                        left: -30,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: const BoxDecoration(
                            color: Color(0x88F8C8D4),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),

                      // Back arrow
                      Positioned(
                        top: 14,
                        left: 8,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Color(0xFF252034)),
                          onPressed: () => Navigator.maybePop(context),
                        ),
                      ),

                      // Small logo
                      const Positioned(
                        top: 22,
                        left: 0,
                        right: 0,
                        child: Icon(Icons.spa_rounded,
                            color: AppColors.purple, size: 26),
                      ),

                      // Skip
                      Positioned(
                        top: 22,
                        right: 20,
                        child: GestureDetector(
                          onTap: () {
                           Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const MoodScreen()),
);
                          },
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF252034),
                            ),
                          ),
                        ),
                      ),

                      // Illustration
                      const Positioned(
                        top: 52,
                        left: 0,
                        right: 0,
                        child: Center(child: _CalendarIllustration()),
                      ),

                      // White bottom sheet
                      Positioned(
                        top: 205,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(36),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          child: Column(
                            children: [
                              _dots(),
                              const SizedBox(height: 16),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Pick a daily goal that works for you',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w500,
                                          height: 1.25,
                                          color: Color(0xFF252034),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'You can always change this later.',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF75677D),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      ...List.generate(
                                        _goals.length,
                                        (i) => _goalOption(i),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Material(
                                  color: AppColors.purple,
                                  shape: const CircleBorder(),
                                  elevation: 4,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () {
                                     Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const MoodScreen()),
);
                                    },
                                    child: const SizedBox(
                                      width: 60,
                                      height: 60,
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _goalOption(int index) {
    final bool selected = _selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() => _selected = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEFE8FB) : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? AppColors.purple : const Color(0xFFDDD0F3),
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Text(
            _goals[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              color: const Color(0xFF252034),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final bool active = i == 1;
        return Container(
          width: active ? 30 : 9,
          height: 9,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.purple : const Color(0xFFF8C8D4),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}

// Calendar illustration (Flutter widgets se bani hui, image ki zaroorat nahi)
class _CalendarIllustration extends StatelessWidget {
  const _CalendarIllustration();

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF2B4A47);
    const l = Color(0xFFE0D4F5);
    const p = Color(0xFFA99AE8);
    const pk = Color(0xFFF8C8D4);
    const o = Color(0xFFF2A07B);
    const rows = [
      [l, l, p, o],
      [pk, l, l, p],
    ];

    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFE6F7F1),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 98,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: dark, width: 3),
            ),
            child: Column(
              children: [
                Container(
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF9B7FD6),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(6)),
                  ),
                ),
                const SizedBox(height: 10),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final c in r)
                          Container(
                            width: 15,
                            height: 13,
                            decoration: BoxDecoration(
                              color: c,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 22,
            left: 50,
            child: Container(
              width: 7,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFF6B7FD7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            top: 22,
            right: 50,
            child: Container(
              width: 7,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFF6B7FD7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 16,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFE58BA5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}