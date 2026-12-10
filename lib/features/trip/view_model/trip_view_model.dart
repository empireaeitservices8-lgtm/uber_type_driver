import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/view/cancel_trip.dart';
import 'package:uber_type_driver/features/trip/view/chat_with_rider.dart';
import 'package:uber_type_driver/features/trip/view/collect_payment.dart';
import 'package:uber_type_driver/providers/view_model.dart';

enum TripStage {
  rideRequest,
  navigateToPickup,
  arrivedAtPickup,
  tripInProgress,
}

class TripViewModel extends ViewModel {
  static const int initialRequestSeconds = 15;
  static const int initialFreeWaitSeconds = 150; // 02:30
  static const int pinLength = 4;

  TripStage _stage = TripStage.rideRequest;
  int _requestSecondsLeft = initialRequestSeconds;
  int _freeWaitSecondsLeft = initialFreeWaitSeconds;
  String _pin = '';
  String? _pinError;

  Timer? _requestTimer;
  Timer? _waitTimer;

  // Trip data
  final String vehicleCategory = 'XLIV GO Comfort';
  final String paymentMethod = 'Cash payment';
  final String fare = '₹240';
  final String estimatedEarning = '₹204';
  final String tripDistance = '5.8 km';
  final String riderName = 'Alex M.';
  final String riderInitial = 'A';
  final String riderRating = '4.9';
  final int riderTrips = 128;
  final String pickupAddress = 'Central Mall, Gate 2';
  final String pickupMeta = '1.2 km · 4 min';
  final String dropoffAddress = 'Tech Park, Block B';
  final String dropoffMeta = '5.8 km · 22 min';

  TripStage get stage => _stage;
  int get requestSecondsLeft => _requestSecondsLeft;
  double get requestProgress => _requestSecondsLeft / initialRequestSeconds;
  int get freeWaitSecondsLeft => _freeWaitSecondsLeft;
  String get pin => _pin;
  String? get pinError => _pinError;

  String get formattedFreeWait {
    final mins = (_freeWaitSecondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_freeWaitSecondsLeft % 60).toString().padLeft(2, '0');
    return '$mins:$secs free wait';
  }

  void startRequestCountdown({required VoidCallback onExpired}) {
    _requestTimer?.cancel();
    _requestSecondsLeft = initialRequestSeconds;
    notifyListeners();

    _requestTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_stage != TripStage.rideRequest) {
        timer.cancel();
        return;
      }
      if (_requestSecondsLeft <= 1) {
        _requestSecondsLeft = 0;
        timer.cancel();
        notifyListeners();
        onExpired();
      } else {
        _requestSecondsLeft--;
        notifyListeners();
      }
    });
  }

  void acceptRide() {
    _requestTimer?.cancel();
    _stage = TripStage.navigateToPickup;
    notifyListeners();
  }

  void declineRide(BuildContext context) {
    _requestTimer?.cancel();
    Navigator.of(context).pop();
  }

  void markArrived() {
    _stage = TripStage.arrivedAtPickup;
    _pin = '';
    _pinError = null;
    _startFreeWaitTimer();
    notifyListeners();
  }

  void _startFreeWaitTimer() {
    _waitTimer?.cancel();
    _freeWaitSecondsLeft = initialFreeWaitSeconds;

    _waitTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_stage != TripStage.arrivedAtPickup) {
        timer.cancel();
        return;
      }
      if (_freeWaitSecondsLeft <= 1) {
        _freeWaitSecondsLeft = 0;
        timer.cancel();
      } else {
        _freeWaitSecondsLeft--;
      }
      notifyListeners();
    });
  }

  void updatePin(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    _pin = digits.length > pinLength ? digits.substring(0, pinLength) : digits;
    if (_pinError != null) {
      _pinError = null;
    }
    notifyListeners();
  }

  void startTrip() {
    if (_pin.length < pinLength) {
      _pinError = 'Enter the 4-digit PIN from Alex to start the trip';
      notifyListeners();
      return;
    }
    _waitTimer?.cancel();
    _pinError = null;
    _stage = TripStage.tripInProgress;
    notifyListeners();
  }

  void openChat(BuildContext context) {
    Navigator.pushNamed(context, ChatWithRiderScreen.routeName);
  }

  void cancelTrip(BuildContext context) {
    Navigator.pushNamed(context, CancelTripScreen.routeName);
  }

  void endTrip(BuildContext context) {
    _requestTimer?.cancel();
    _waitTimer?.cancel();
    Navigator.pushNamed(context, CollectPaymentScreen.routeName);
  }

  void showQuickActionMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _requestTimer?.cancel();
    _waitTimer?.cancel();
    super.dispose();
  }
}
