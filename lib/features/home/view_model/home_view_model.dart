import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/view/trip.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class HomeViewModel extends ViewModel {
  static const int dummyRideCountdownSeconds = 5;

  bool _isOnline = false;
  bool _hasUnreadNotifications = true;
  int _dummyRideSecondsLeft = dummyRideCountdownSeconds;
  Timer? _incomingRideTimer;

  final int tripsToday = 6;
  final String onlineHours = '4.5h';
  final double rating = 4.92;
  final String todayEarnings = '₹1,240';
  final String demandAlert = 'High demand near City Mall · 1.4x';

  bool get isOnline => _isOnline;
  bool get hasUnreadNotifications => _hasUnreadNotifications;
  int get dummyRideSecondsLeft => _dummyRideSecondsLeft;

  void goOnline(BuildContext context) {
    if (_isOnline) return;
    _isOnline = true;
    notifyListeners();
    _startDummyRideTimer(context);
  }

  void goOffline() {
    _incomingRideTimer?.cancel();
    if (!_isOnline) return;
    _isOnline = false;
    _dummyRideSecondsLeft = dummyRideCountdownSeconds;
    notifyListeners();
  }

  void toggleOnlineStatus(BuildContext context) {
    if (_isOnline) {
      goOffline();
    } else {
      goOnline(context);
    }
  }

  Future<void> openIncomingRide(BuildContext context) async {
    _incomingRideTimer?.cancel();
    if (!context.mounted) return;
    await Navigator.pushNamed(context, TripScreen.routeName);
    if (_isOnline && context.mounted) {
      _startDummyRideTimer(context);
    }
  }

  void _startDummyRideTimer(BuildContext context) {
    _incomingRideTimer?.cancel();
    _dummyRideSecondsLeft = dummyRideCountdownSeconds;
    notifyListeners();

    _incomingRideTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isOnline || !context.mounted) {
        timer.cancel();
        return;
      }
      if (_dummyRideSecondsLeft <= 1) {
        timer.cancel();
        _dummyRideSecondsLeft = 0;
        notifyListeners();
        openIncomingRide(context);
      } else {
        _dummyRideSecondsLeft--;
        notifyListeners();
      }
    });
  }

  void markNotificationsRead() {
    if (!_hasUnreadNotifications) return;
    _hasUnreadNotifications = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _incomingRideTimer?.cancel();
    super.dispose();
  }
}
