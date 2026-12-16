import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'intro_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
        curve: Curves.easeOutCubic,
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
                child: Stack(
                  children: [

                    // Background Decoration
                    Positioned(
                      top: 230,
                      left: -35,
                      child: Icon(
                        Icons.spa,
                        size: 75,
                        color: Colors.white.withOpacity(0.25),
                      ),
                    ),

                    Positioned(
                      top: 440,
                      right: -30,
                      child: Icon(
                        Icons.local_florist,
                        size: 90,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),

                    // Main Content
                    Center(
                      child: SingleChildScrollView(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                const SizedBox(height: 30),

                                // Aura Logo
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.spa_rounded,
                                    color: AppColors.purple,
                                    size: 55,
                                  ),
                                ),

                                const SizedBox(height: 22),

                                // App Name
                                const Text(
                                  'Aura',
                                  style: TextStyle(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 3,
                                    color: Color(0xFF252034),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // Tagline
                                const Text(
                                  'Live Better. Feel Better.',
                                  style: TextStyle(
                                    fontSize: 17,
                                    letterSpacing: 0.5,
                                    color: Color(0xFF75677D),
                                  ),
                                ),

                                const SizedBox(height: 35),

                                // Meditation Image Background
                                Container(
                                  width: 290,
                                  height: 300,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFF0D9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Stack(
                                    children: [

                                      const Positioned(
                                        top: 25,
                                        right: 40,
                                        child: Icon(
                                          Icons.wb_sunny_rounded,
                                          size: 48,
                                          color: Color(0xFFF5C54A),
                                        ),
                                      ),

                                      // Circular Meditation Image
                                      Center(
                                        child: ClipOval(
                                          child: Image.asset(
                                            'assets/images/meditation.png',
                                            width: 255,
                                            height: 255,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 55),

                                // Page Indicators
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 11,
                                      decoration: BoxDecoration(
                                        color: AppColors.purple,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    _dot(),
                                    const SizedBox(width: 9),
                                    _dot(),
                                  ],
                                ),

                                const SizedBox(height: 65),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Next Button
                    Positioned(
                      bottom: 18,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Material(
                          color: AppColors.purple,
                          shape: const CircleBorder(),
                          elevation: 6,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const IntroScreen(),
                                ),
                              );
                            },
                            child: const SizedBox(
                              width: 68,
                              height: 68,
                              child: Icon(
                                Icons.arrow_downward_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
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

  Widget _dot() {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Color(0xFFE8C9DD),
        shape: BoxShape.circle,
      ),
    );
  }
}