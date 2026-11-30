import 'package:flutter/widgets.dart';

/// Opt-in device measurements from Dart entry. Log only route and data source.
class StartupTrace {
  static const enabled = bool.fromEnvironment('ADA5_TRACE_STARTUP');
  static final _clock = Stopwatch();

  static void start() {
    if (enabled) _clock.start();
  }

  static void mark(String event) {
    if (enabled) {
      debugPrint('ADA5 startup ${_clock.elapsedMilliseconds} ms $event');
    }
  }

  static void afterFrame(String event) {
    if (enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mark(event));
    }
  }
}
