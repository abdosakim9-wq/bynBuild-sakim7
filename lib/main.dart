import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'عداد تنازلي',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const CountdownPage(),
    );
  }
}

class CountdownPage extends StatefulWidget {
  const CountdownPage({super.key});

  @override
  State<CountdownPage> createState() => _CountdownPageState();
}

class _CountdownPageState extends State<CountdownPage> {
  static const _total = Duration(seconds: 50);

  Duration _remaining = _total;
  DateTime? _endAt;
  Timer? _timer;

  bool get _running => _timer != null;
  bool get _finished => _remaining == Duration.zero;
  bool get _started => _remaining != _total;
  int get _seconds => (_remaining.inMilliseconds + 999) ~/ 1000;

  void _start() {
    if (_finished) _remaining = _total;
    _endAt = DateTime.now().add(_remaining);
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) => _tick());
    setState(() {});
  }

  void _tick() {
    final left = _endAt!.difference(DateTime.now());
    if (left <= Duration.zero) {
      _timer?.cancel();
      _timer = null;
      setState(() => _remaining = Duration.zero);
      HapticFeedback.vibrate();
      SystemSound.play(SystemSoundType.alert);
    } else {
      setState(() => _remaining = left);
    }
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
    setState(() {});
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    setState(() => _remaining = _total);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _status {
    if (_finished) return 'انتهى الوقت!';
    if (_running) return 'جارٍ العد...';
    if (_started) return 'متوقف مؤقتًا';
    return 'اضغط ابدأ';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final urgent = _seconds <= 10;
    final color = urgent ? scheme.error : scheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('عداد تنازلي'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final side = min(c.maxWidth, c.maxHeight) * 0.9;
                    return Center(
                      child: SizedBox.square(
                        dimension: side,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: _remaining.inMilliseconds /
                                  _total.inMilliseconds,
                              strokeWidth: max(8, side * 0.05),
                              color: color,
                              backgroundColor: scheme.surfaceContainerHighest,
                              strokeCap: StrokeCap.round,
                            ),
                            Padding(
                              padding: EdgeInsets.all(side * 0.18),
                              child: FittedBox(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$_seconds',
                                      style: TextStyle(
                                        fontSize: 120,
                                        fontWeight: FontWeight.bold,
                                        color: color,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                    Text(
                                      _status,
                                      style: TextStyle(
                                        fontSize: 28,
                                        color: scheme.onSurfaceVariant,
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
                  },
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _running ? _pause : _start,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running
                        ? 'إيقاف مؤقت'
                        : (_started && !_finished ? 'استئناف' : 'ابدأ')),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(160, 56),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _started ? _reset : null,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('إعادة'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(160, 56),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
