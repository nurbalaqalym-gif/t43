import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const FocusBarometerApp());
}

class FocusBarometerApp extends StatelessWidget {
  const FocusBarometerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Барометр фокуса',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0C1116),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2DD4BF),
          secondary: Color(0xFF60A5FA),
        ),
      ),
      home: const FocusScreen(),
    );
  }
}

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const int _targetSeconds = 30;
  static const int _tickMs = 100;

  Timer? _ticker;
  bool _isHolding = false;
  int _elapsedMs = 0;
  int _bestMs = 0;
  int _completedCycles = 0;
  String _statusText =
      'Нажми и удерживай кнопку, чтобы набрать 30 секунд фокуса';

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startHolding() {
    _ticker?.cancel();
    setState(() {
      _isHolding = true;
      _elapsedMs = 0;
      _statusText = 'Держи внимание... дыши ровно';
    });

    _ticker = Timer.periodic(const Duration(milliseconds: _tickMs), (timer) {
      if (!mounted) return;
      final nextMs = _elapsedMs + _tickMs;
      final targetMs = _targetSeconds * 1000;

      if (nextMs >= targetMs) {
        timer.cancel();
        setState(() {
          _elapsedMs = targetMs;
          _isHolding = false;
          _completedCycles++;
          if (_elapsedMs > _bestMs) {
            _bestMs = _elapsedMs;
          }
          _statusText = 'Цикл завершён! Отпустил на финише.';
        });
      } else {
        setState(() {
          _elapsedMs = nextMs;
          if (_elapsedMs > _bestMs) {
            _bestMs = _elapsedMs;
          }
        });
      }
    });
  }

  void _stopHolding() {
    if (!_isHolding) return;
    _ticker?.cancel();
    final sec = (_elapsedMs / 1000).toStringAsFixed(1);
    setState(() {
      _isHolding = false;
      _statusText = 'Отпустил на $sec сек. Попробуй дотянуть до 30.0 сек';
    });
  }

  String _formatSeconds(int ms) {
    return '${(ms / 1000).toStringAsFixed(1)} с';
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = _targetSeconds * 1000;
    final progress = (_elapsedMs / totalMs).clamp(0.0, 1.0);
    final circleScale = 0.72 + (progress * 0.38);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Барометр фокуса'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Циклов',
                    value: '$_completedCycles',
                    accent: const Color(0xFF2DD4BF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    label: 'Лучший упор',
                    value: _formatSeconds(_bestMs),
                    accent: const Color(0xFF60A5FA),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _statusText,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            Expanded(
              child: Center(
                child: Transform.scale(
                  scale: circleScale,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(
                        0xFF2DD4BF,
                      ).withOpacity(_isHolding ? 0.22 : 0.10),
                      border: Border.all(
                        color: _isHolding
                            ? const Color(0xFF2DD4BF)
                            : Colors.white24,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatSeconds(_elapsedMs),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'из 30.0 с',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF2DD4BF),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTapDown: (_) => _startHolding(),
              onTapUp: (_) => _stopHolding(),
              onTapCancel: _stopHolding,
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: _isHolding
                      ? const Color(0xFF14B8A6)
                      : const Color(0xFF2DD4BF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    _isHolding ? 'УДЕРЖИВАЙ...' : 'НАЖМИ И ДЕРЖИ',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141B24),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
