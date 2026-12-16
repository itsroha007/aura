import 'package:flutter/material.dart';

const _purple = Color(0xFF7952B8);

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController ctrl = AnimationController(
    vsync: this,
    value: 0,
  );

  bool running = false;
  int session = 0;
  int cycles = 0;
  String phase = 'Tap Start to begin';

  @override
  void dispose() {
    running = false;
    session++;
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final id = ++session;
    setState(() {
      running = true;
      cycles = 0;
    });

    bool alive() => running && mounted && id == session;

    while (alive()) {
      setState(() => phase = 'Breathe in');
      await ctrl.animateTo(1,
          duration: const Duration(seconds: 4), curve: Curves.easeInOut);
      if (!alive()) break;

      setState(() => phase = 'Hold');
      await Future.delayed(const Duration(seconds: 2));
      if (!alive()) break;

      setState(() => phase = 'Breathe out');
      await ctrl.animateTo(0,
          duration: const Duration(seconds: 6), curve: Curves.easeInOut);
      if (!alive()) break;

      setState(() => cycles++);
    }
  }

  void _stop() {
    session++;
    ctrl.stop(canceled: false);
    ctrl.animateTo(0, duration: const Duration(milliseconds: 600));
    setState(() {
      running = false;
      phase = 'Tap Start to begin';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1FD),
      appBar: AppBar(title: const Text('Breathing'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Breathe Slowly and deeply. Calm your mind and body',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: ctrl,
                  builder: (context, _) {
                    final size = 150 + 110 * ctrl.value;
                    return Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB79CE8), _purple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _purple.withAlpha(70),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        phase,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Text('Completed cycles: $cycles',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('4 sec in •  2 sec hold  •  6 sec out',
                style: TextStyle(fontSize: 12, color: Colors.black45)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _purple),
                onPressed: running ? _stop : _start,
                child: Text(running ? 'Stop' : 'Start'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}