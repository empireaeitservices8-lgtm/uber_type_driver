import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view/personal_details.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class OtpVerifyViewModel extends ViewModel {
  static const int otpLength = 4;
  static const int initialResendSeconds = 30;

  final List<String> _digits = List<String>.filled(otpLength, '');
  int _activeIndex = 0;
  int _secondsRemaining = initialResendSeconds;
  String? _errorMessage;
  bool _isVerifying = false;
  Timer? _resendTimer;

  List<String> get digits => List.unmodifiable(_digits);
  int get activeIndex => _activeIndex;
  int get secondsRemaining => _secondsRemaining;
  String? get errorMessage => _errorMessage;
  bool get isVerifying => _isVerifying;
  bool get canResend => _secondsRemaining == 0;
  String get otpCode => _digits.join();
  bool get isComplete => _digits.every((d) => d.isNotEmpty);

  String get formattedTimer {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void startResendTimer() {
    _resendTimer?.cancel();
    _secondsRemaining = initialResendSeconds;
    notifyListeners();

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        _secondsRemaining = 0;
        timer.cancel();
      } else {
        _secondsRemaining--;
      }
      notifyListeners();
    });
  }

  void selectSlot(int index) {
    if (index < 0 || index >= otpLength) return;
    _activeIndex = index;
    notifyListeners();
  }

  void appendDigit(String digit) {
    if (_isVerifying) return;
    _errorMessage = null;

    if (_activeIndex < otpLength) {
      _digits[_activeIndex] = digit;
      if (_activeIndex < otpLength - 1) {
        _activeIndex++;
      } else {
        final nextEmpty = _digits.indexWhere((d) => d.isEmpty);
        if (nextEmpty != -1) {
          _activeIndex = nextEmpty;
        }
      }
      notifyListeners();
    }
  }

  void deleteDigit() {
    if (_isVerifying) return;
    _errorMessage = null;

    if (_digits[_activeIndex].isNotEmpty) {
      _digits[_activeIndex] = '';
    } else if (_activeIndex > 0) {
      _activeIndex--;
      _digits[_activeIndex] = '';
    }
    notifyListeners();
  }

  void resendCode(BuildContext context) {
    if (!canResend) return;
    for (int i = 0; i < otpLength; i++) {
      _digits[i] = '';
    }
    _activeIndex = 0;
    _errorMessage = null;
    startResendTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('A new verification code has been sent'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> verifyOtp(BuildContext context) async {
    if (!isComplete) {
      _errorMessage = 'Please enter the 4-digit verification code';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isVerifying = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 700));

    _isVerifying = false;
    notifyListeners();

    if (!context.mounted) return;
    Navigator.pushNamed(context, PersonalDetailsScreen.routeName);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
