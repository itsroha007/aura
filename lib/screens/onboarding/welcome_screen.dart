import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../authentication/auth/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _enterApp(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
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
                border: Border.all(
                  color: AppColors.purple,
                  width: 5,
                ),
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
                        top: 200,
                        left: -30,
                        child: Container(
                          width: 80,
                          height: 80,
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
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Color(0xFF252034),
                          ),
                          onPressed: () => Navigator.maybePop(context),
                        ),
                      ),

                      // Small logo
                      const Positioned(
                        top: 22,
                        left: 0,
                        right: 0,
                        child: Icon(
                          Icons.spa_rounded,
                          color: AppColors.purple,
                          size: 26,
                        ),
                      ),

                      // Flower illustration
                      const Positioned(
                        top: 56,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: CustomPaint(
                            size: Size(230, 230),
                            painter: _FlowerPainter(),
                          ),
                        ),
                      ),

                      // White bottom sheet
                      Positioned(
                        top: 300,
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
                          padding: const EdgeInsets.fromLTRB(
                            24, 30, 24, 20,
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Welcome to Aura',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF252034),
                                ),
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'We will guide you from here.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF75677D),
                                ),
                              ),

                              const Spacer(),

                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: ElevatedButton(
                                  onPressed: () => _enterApp(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.purple,
                                    foregroundColor: Colors.white,
                                    elevation: 3,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Enter the app',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              const Text(
                                'You can adjust your journey anytime.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF75677D),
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
}

// Flower illustration
class _FlowerPainter extends CustomPainter {
  const _FlowerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 160;

    Offset p(double x, double y) => Offset(x * s, y * s);

    // Background circle
    canvas.drawCircle(
      p(80, 80),
      76 * s,
      Paint()..color = const Color(0xFFFFF1F4),
    );

    // Stem
    canvas.drawLine(
      p(80, 150),
      p(80, 86),
      Paint()
        ..color = const Color(0xFF3E9F73)
        ..strokeWidth = 5 * s
        ..strokeCap = StrokeCap.round,
    );

    // Leaves
    final leaf1 = Path()
      ..moveTo(80 * s, 126 * s)
      ..cubicTo(60 * s, 126 * s, 50 * s, 112 * s, 52 * s, 98 * s)
      ..cubicTo(70 * s, 98 * s, 82 * s, 108 * s, 80 * s, 126 * s)
      ..close();

    canvas.drawPath(
      leaf1,
      Paint()..color = const Color(0xFF5BBF8A),
    );

    final leaf2 = Path()
      ..moveTo(80 * s, 112 * s)
      ..cubicTo(100 * s, 112 * s, 112 * s, 98 * s, 108 * s, 84 * s)
      ..cubicTo(92 * s, 84 * s, 78 * s, 96 * s, 80 * s, 112 * s)
      ..close();

    canvas.drawPath(
      leaf2,
      Paint()..color = const Color(0xFF3E9F73),
    );

    // Petals
    final petal = Paint()..color = const Color(0xFFF59BB5);

    for (final o in [
      p(80, 42),
      p(106, 58),
      p(98, 86),
      p(62, 86),
      p(54, 58),
    ]) {
      canvas.drawCircle(o, 17 * s, petal);
    }

    // Center of flower
    canvas.drawCircle(
      p(80, 66),
      19 * s,
      Paint()..color = const Color(0xFFF6C453),
    );

    // Eyes
    final dark = Paint()..color = const Color(0xFF2B2A33);

    canvas.drawCircle(p(73, 63), 2.5 * s, dark);
    canvas.drawCircle(p(87, 63), 2.5 * s, dark);

    // Smile
    final smile = Path()
      ..moveTo(72 * s, 71 * s)
      ..quadraticBezierTo(80 * s, 79 * s, 88 * s, 71 * s);

    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF2B2A33)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * s
        ..strokeCap = StrokeCap.round,
    );

    // Small decorations
    canvas.drawCircle(
      p(34, 40),
      5 * s,
      Paint()..color = const Color(0xFFCDBEF0),
    );

    canvas.drawCircle(
      p(128, 120),
      6 * s,
      Paint()..color = const Color(0xFFF8C8D4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}