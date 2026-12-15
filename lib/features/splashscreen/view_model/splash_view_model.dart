import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/splashscreen/repo/splash_repo.dart';

class SplashViewModel extends ViewModel {
  final SplashRepo _repo = SplashRepo();
  Timer? _navigationTimer;
  bool _hasNavigated = false;

  void startSplashSequence({
    required ValueChanged<bool> onComplete,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    _navigationTimer?.cancel();
    _navigationTimer = Timer(duration, () async {
      if (_hasNavigated) return;
      _hasNavigated = true;
      final isLoggedIn = await _repo.hasActiveSession();
      onComplete(isLoggedIn);
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }
}
