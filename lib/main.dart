import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const PendulumWaveApp());
}

class PendulumWaveApp extends StatelessWidget {
  const PendulumWaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pendulum Wave Simulator',
      theme: ThemeData.dark(useMaterial3: true),
      home: const PendulumWaveScreen(),
    );
  }
}

class PendulumWaveScreen extends StatefulWidget {
  const PendulumWaveScreen({super.key});

  @override
  State<PendulumWaveScreen> createState() => _PendulumWaveScreenState();
}

class _PendulumWaveScreenState extends State<PendulumWaveScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _elapsedSec = 0.0;
  DateTime _lastTick = DateTime.now();

  bool _isPlaying = true;
  bool _showConnectingWave = true;
  int _pendulumCount = 16;
  double _speedMultiplier = 1.0;
  int _themeIndex = 0;

  final List<(String, Color, Color)> _themes = const [
    ('Cyber Cyan', Colors.cyanAccent, Colors.purpleAccent),
    ('Neon Sunset', Colors.amberAccent, Colors.pinkAccent),
    ('Aurora Borealis', Colors.greenAccent, Colors.lightBlueAccent),
  ];

  @override
  void initState() {
    super.initState();
    _lastTick = DateTime.now();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..addListener(() {
            final now = DateTime.now();
            final dt = (now.difference(_lastTick).inMicroseconds / 1000000.0)
                .clamp(0.0, 0.05);
            _lastTick = now;
            if (_isPlaying) {
              setState(() {
                _elapsedSec += dt * _speedMultiplier;
              });
            }
          });
    _controller.repeat();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      _lastTick = DateTime.now();
    });
  }

  void _resetWave() {
    setState(() {
      _elapsedSec = 0.0;
      _lastTick = DateTime.now();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = _themes[_themeIndex];
    final cycleProgress = (_elapsedSec % 60.0) / 60.0;

    return Scaffold(
      backgroundColor: const Color(0xFF070A12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Pendulum Wave Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () =>
                setState(() => _showConnectingWave = !_showConnectingWave),
            icon: Icon(
              _showConnectingWave ? Icons.timeline : Icons.scatter_plot,
            ),
            tooltip: 'Toggle Wave Spine',
          ),
          IconButton(
            onPressed: _resetWave,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Phase',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(_themes.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: ChoiceChip(
                        label: Text(
                          _themes[i].$1,
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: _themeIndex == i,
                        onSelected: (_) => setState(() => _themeIndex = i),
                      ),
                    );
                  }),
                ),
                Text(
                  'Cycle: ${(cycleProgress * 100).round()}%',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: activeTheme.$2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B101D),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: activeTheme.$2.withValues(alpha: 0.3),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: CustomPaint(
                    painter: _PendulumWavePainter(
                      elapsedSec: _elapsedSec,
                      count: _pendulumCount,
                      showSpine: _showConnectingWave,
                      colorA: activeTheme.$2,
                      colorB: activeTheme.$3,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const SizedBox(
                  width: 96,
                  child: Text(
                    'Pendulums:',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _pendulumCount.toDouble(),
                    min: 8,
                    max: 24,
                    divisions: 16,
                    activeColor: activeTheme.$2,
                    onChanged: (v) =>
                        setState(() => _pendulumCount = v.round()),
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '$_pendulumCount',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const SizedBox(
                  width: 96,
                  child: Text(
                    'Wave Speed:',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _speedMultiplier,
                    min: 0.25,
                    max: 2.5,
                    activeColor: activeTheme.$2,
                    onChanged: (v) => setState(() => _speedMultiplier = v),
                  ),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    '${_speedMultiplier.toStringAsFixed(1)}x',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _togglePlay,
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                label: Text(
                  _isPlaying
                      ? 'Pause Harmonic Motion'
                      : 'Resume Harmonic Motion',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _isPlaying
                      ? Colors.amberAccent
                      : activeTheme.$2,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendulumWavePainter extends CustomPainter {
  final double elapsedSec;
  final int count;
  final bool showSpine;
  final Color colorA;
  final Color colorB;

  _PendulumWavePainter({
    required this.elapsedSec,
    required this.count,
    required this.showSpine,
    required this.colorA,
    required this.colorB,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final maxSwingX = size.width * 0.40;
    final topPad = 24.0;
    final usableHeight = size.height - 48.0;
    final rowSpacing = usableHeight / (count + 1);

    // Center equilibrium axis
    canvas.drawLine(
      Offset(centerX, topPad),
      Offset(centerX, size.height - topPad),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..strokeWidth = 1.2,
    );

    final spinePath = Path();
    const double cycleDuration = 60.0;
    const int baseOscillations = 24;

    for (int i = 0; i < count; i++) {
      final t = count > 1 ? i / (count - 1) : 0.0;
      final bobColor = Color.lerp(colorA, colorB, t) ?? colorA;

      // Each pendulum executes (baseOscillations + i) full cycles per 60 seconds
      final frequency = (baseOscillations + i) / cycleDuration;
      final phase = 2 * pi * frequency * elapsedSec;
      final x = centerX + sin(phase) * maxSwingX;
      final y = topPad + (i + 1) * rowSpacing;
      final pos = Offset(x, y);

      if (i == 0) {
        spinePath.moveTo(pos.dx, pos.dy);
      } else {
        spinePath.lineTo(pos.dx, pos.dy);
      }

      // Horizontal suspension guide
      canvas.drawLine(
        Offset(centerX, y),
        pos,
        Paint()
          ..color = bobColor.withValues(alpha: 0.25)
          ..strokeWidth = 1.5,
      );

      // Glow halo
      canvas.drawCircle(
        pos,
        11,
        Paint()..color = bobColor.withValues(alpha: 0.22),
      );

      // Pendulum bob
      canvas.drawCircle(pos, 6.2, Paint()..color = bobColor);
      canvas.drawCircle(pos, 2.2, Paint()..color = Colors.white);
    }

    if (showSpine && count > 1) {
      canvas.drawPath(
        spinePath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PendulumWavePainter oldDelegate) => true;
}
