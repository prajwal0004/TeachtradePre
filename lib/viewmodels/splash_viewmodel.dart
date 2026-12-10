import 'package:flutter/foundation.dart';

import '../models/splash_model.dart';

/// Drives the splash screen. There is no backend yet, so [initialize] only
/// simulates start-up work. Swap the delays for real init (auth check,
/// remote config, etc.) later without touching the page.
class SplashViewModel extends ChangeNotifier {
  SplashViewModel({SplashModel model = const SplashModel()}) : _model = model;

  final SplashModel _model;

  double _progress = 0;
  bool _isReady = false;
  bool _disposed = false;

  SplashModel get model => _model;

  double get progress => _progress;

  bool get isReady => _isReady;

  Duration get loadDuration => _model.loadDuration;

  String get statusLabel => _isReady ? _model.readyLabel : _model.loadingLabel;

  Future<void> initialize() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    _progress = 1;
    _notify();
    await Future<void>.delayed(_model.loadDuration);

    _isReady = true;
    _notify();
    await Future<void>.delayed(_model.readyHold);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
