import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import '../../theme/app_theme.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  static const List<Color> _moodColors = [
    Color(0xFF4B5563),
    Color(0xFFF0746E),
    Color(0xFFB08968),
    Color(0xFFF6C453),
    Color(0xFF8FD3A8),
  ];

  int _selectedMood = 3;
  final TextEditingController _wordController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  // Skip aur Next dono yahan aayenge. Welcome page banne par yahan navigation lagayenge.
    void _goNext() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
    );
  }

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
                          onTap: _goNext,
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
                        child: Center(child: _TreePoseIllustration()),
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
                                        'How are you feeling right now?',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w500,
                                          height: 1.25,
                                          color: Color(0xFF252034),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      Wrap(
                                        alignment: WrapAlignment.spaceEvenly,
                                        spacing: 6,
                                        runSpacing: 10,
                                        children: List.generate(
                                          5,
                                          (i) => _moodFace(i),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      const Text(
                                        'Describe it in a word (optional)',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF75677D),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      TextField(
                                        controller: _wordController,
                                        decoration: InputDecoration(
                                          hintText: 'Type here',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF75677D),
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.edit_outlined,
                                            color: AppColors.purple,
                                            size: 20,
                                          ),
                                          filled: true,
                                          fillColor: const Color(0xFFF6F1FD),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 16),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            borderSide: const BorderSide(
                                              color: Color(0xFFE0D4F5),
                                              width: 1.5,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            borderSide: const BorderSide(
                                              color: AppColors.purple,
                                              width: 2,
                                            ),
                                          ),
                                        ),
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
                                    onTap: _goNext,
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

  Widget _moodFace(int index) {
    final bool selected = _selectedMood == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMood = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.purple : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: SizedBox(
          width: 40,
          height: 40,
          child: CustomPaint(
            painter: _FacePainter(_moodColors[index], index),
          ),
        ),
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final bool active = i == 2;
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

// Mood face (circle, aankhen aur muh khud draw hota hai)
class _FacePainter extends CustomPainter {
  final Color color;
  final int type;

  _FacePainter(this.color, this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 34;
    final fill = Paint()..color = color;
    final dark = Paint()..color = const Color(0xFF2B2A33);
    final stroke = Paint()
      ..color = const Color(0xFF2B2A33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(17 * s, 17 * s), 16 * s, fill);
    canvas.drawCircle(Offset(11 * s, 14 * s), 2 * s, dark);
    canvas.drawCircle(Offset(23 * s, 14 * s), 2 * s, dark);

    if (type == 1) {
      canvas.drawLine(Offset(7 * s, 9 * s), Offset(14 * s, 12 * s), stroke);
      canvas.drawLine(Offset(27 * s, 9 * s), Offset(20 * s, 12 * s), stroke);
    }

    final path = Path();
    switch (type) {
      case 0:
        path.moveTo(10 * s, 25 * s);
        path.quadraticBezierTo(17 * s, 18 * s, 24 * s, 25 * s);
        break;
      case 1:
        path.moveTo(10 * s, 25 * s);
        path.quadraticBezierTo(17 * s, 19 * s, 24 * s, 25 * s);
        break;
      case 2:
        path.moveTo(11 * s, 24 * s);
        path.lineTo(23 * s, 24 * s);
        break;
      case 3:
        path.moveTo(10 * s, 21 * s);
        path.quadraticBezierTo(17 * s, 28 * s, 24 * s, 21 * s);
        break;
      default:
        path.moveTo(9 * s, 20 * s);
        path.quadraticBezierTo(17 * s, 30 * s, 25 * s, 20 * s);
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.type != type;
  }
}

// Tree pose illustration (Flutter widgets se bani hui, image ki zaroorat nahi)
class _TreePoseIllustration extends StatelessWidget {
  const _TreePoseIllustration();

  Widget _circle(double d, Color c) {
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
  }

  Widget _tree(Color c, double w, double h) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(w),
          ),
        ),
        Container(width: 6, height: 30, color: const Color(0xFF7A5C4A)),
      ],
    );
  }

  Widget _limb(double w, double h, Color c) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(w / 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const skin = Color(0xFFE8B08E);
    const purple2 = Color(0xFF8E7FE0);

    return SizedBox(
      width: 150,
      height: 150,
      child: ClipOval(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(color: const Color(0xFFDDE8FA)),
            ),
            Positioned(
              top: 24,
              right: 30,
              child: _circle(20, const Color(0xFFFFF6D6)),
            ),
            Positioned(
              bottom: -34,
              left: -25,
              right: -25,
              child: Container(
                height: 84,
                decoration: const BoxDecoration(
                  color: Color(0xFF8FD3A8),
                  borderRadius: BorderRadius.all(Radius.elliptical(130, 60)),
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 30,
              child: _tree(const Color(0xFF3E9F73), 36, 52),
            ),
            Positioned(
              right: 20,
              bottom: 30,
              child: _tree(const Color(0xFF5BBF8A), 34, 50),
            ),
            Align(
              alignment: const Alignment(0, 0.3),
              child: SizedBox(
                width: 50,
                height: 104,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 0,
                      left: 20,
                      child: _circle(10, const Color(0xFF2B2A33)),
                    ),
                    Positioned(top: 7, left: 16, child: _circle(18, skin)),
                    Positioned(
                      top: 27,
                      left: 16,
                      child: Container(
                        width: 18,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF29C86),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 38,
                      left: 22,
                      child: _limb(6, 9, skin),
                    ),
                    Positioned(
                      top: 58,
                      left: 21,
                      child: _limb(9, 40, purple2),
                    ),
                    Positioned(
                      top: 64,
                      left: 28,
                      child: Transform.rotate(
                        angle: -0.9,
                        child: _limb(8, 26, purple2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}