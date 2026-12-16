import 'package:flutter/material.dart';
import 'goals_screen.dart';
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7952B8);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE9DDF8),
              Color(0xFFF7E5F0),
              Color(0xFFFFDDE0),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: purple,
                  width: 5,
                ),
                borderRadius: BorderRadius.circular(45),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(39),
                child: Column(
                  children: [

                    // TOP ILLUSTRATION SECTION

                    Expanded(
                      flex: 6,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [

                              // Decorative shapes
                              Positioned(
                                top: 55,
                                left: -35,
                                child: _decoration(
                                  110,
                                  const Color(0xFFD9C8F4),
                                ),
                              ),

                              Positioned(
                                top: 35,
                                right: -45,
                                child: _decoration(
                                  120,
                                  const Color(0xFFD9C8F4),
                                ),
                              ),

                              Positioned(
                                bottom: 45,
                                left: -25,
                                child: _decoration(
                                  85,
                                  const Color(0xFFF5C9D9),
                                ),
                              ),

                              Positioned(
                                bottom: 45,
                                right: -25,
                                child: _decoration(
                                  85,
                                  const Color(0xFFF5C9D9),
                                ),
                              ),

                              // Main illustration circle
                              Container(
                                width: constraints.maxWidth * 0.85,
                                height: constraints.maxHeight * 0.85,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFF0D9),
                                  shape: BoxShape.circle,
                                ),
                                child: Stack(
                                  children: [

                                    const Positioned(
                                      top: 30,
                                      right: 45,
                                      child: Icon(
                                        Icons.wb_sunny_rounded,
                                        color: Color(0xFFF5C54A),
                                        size: 55,
                                      ),
                                    ),

                                    Center(
  child: ClipOval(
    child: Image.asset(
      'assets/images/meditation.png',
      width: constraints.maxWidth * 0.78,
      height: constraints.maxHeight * 0.70,
      fit: BoxFit.cover,
    ),
  ),
),
                                  ],
                                ),
                              ),

                              // Small Aura logo
                              const Positioned(
                                top: 18,
                                child: Icon(
                                  Icons.spa_rounded,
                                  size: 39,
                                  color: purple,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    // BOTTOM WHITE CONTENT CARD

                    Expanded(
                      flex: 4,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                          25, 25, 25, 20,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(42),
                          ),
                        ),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Column(
                              children: [

                                const SizedBox(height: 5),

                                const Text(
                                  'Ready to find what helps you feel your best?',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 25,
                                    height: 1.25,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF292438),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                const Text(
                                  'Tell us a little about you, and we will '
                                  'suggest habits that match your pace.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.6,
                                    color: Color(0xFF81788A),
                                  ),
                                ),

                                const Spacer(),
TextButton.icon(
  onPressed: () {
    Navigator.pop(context);
  },
  icon: const Icon(Icons.arrow_back),
  label: const Text('Back'),
),
                            
                                // Get Started Button

                                SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton(
                                   onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const GoalsScreen(),
    ),
  );
},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: purple,
                                      foregroundColor: Colors.white,
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(40),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Get started',
                                          style: TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 25,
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _decoration(double size, Color color) {
    return Container(
      width: size,
      height: size * 0.65,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }
}