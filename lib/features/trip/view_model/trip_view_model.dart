import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/repo/trip_repo.dart';
import 'package:uber_type_driver/features/trip/view/cancel_trip.dart';
import 'package:uber_type_driver/features/trip/view/chat_with_rider.dart';
import 'package:uber_type_driver/features/trip/view/collect_payment.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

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

  final TripRepo _repo = TripRepo();

  TripStage _stage = TripStage.rideRequest;
  int _requestTotalSeconds = initialRequestSeconds;
  int _requestSecondsLeft = initialRequestSeconds;
  int _freeWaitSecondsLeft = initialFreeWaitSeconds;
  String _pin = '';
  String? _pinError;
  bool _isBusy = false;

  Timer? _requestTimer;
  Timer? _waitTimer;

  int? rideId;
  String vehicleCategory = '';
  String paymentMethod = '';
  String fare = '₹0';
  String estimatedEarning = '₹0';
  String tripDistance = '0 km';
  String riderName = '';
  String riderInitial = 'R';
  String riderRating = '0.0';
  int riderTrips = 0;
  String pickupAddress = '';
  String pickupMeta = '';
  String dropoffAddress = '';
  String dropoffMeta = '';

  TripStage get stage => _stage;
  int get requestSecondsLeft => _requestSecondsLeft;
  double get requestProgress =>
      _requestTotalSeconds <= 0 ? 0.0 : _requestSecondsLeft / _requestTotalSeconds;
  int get freeWaitSecondsLeft => _freeWaitSecondsLeft;
  String get pin => _pin;
  String? get pinError => _pinError;
  bool get isBusy => _isBusy;

  void initFromRideData(Map<String, dynamic>? data) {
    if (data == null) return;
    final rawId = data['id'] ?? data['ride_id'];
    if (rawId != null) {
      rideId = int.tryParse(rawId.toString());
    }
    vehicleCategory = (data['vehicle_category'] ??
            data['vehicle_type'] ??
            'XLIV GO Ride')
        .toString();
    paymentMethod =
        (data['payment_method'] ?? data['payment_type'] ?? '').toString();

    final rawFare = data['fare'] ?? data['estimated_fare'] ?? data['amount'];
    if (rawFare != null && rawFare.toString().trim().isNotEmpty) {
      final str = rawFare.toString().trim();
      fare = str.startsWith('₹') ? str : '₹$str';
    }
    final rawEarning =
        data['estimated_earning'] ?? data['driver_earning'] ?? rawFare;
    if (rawEarning != null && rawEarning.toString().trim().isNotEmpty) {
      final str = rawEarning.toString().trim();
      estimatedEarning = str.startsWith('₹') ? str : '₹$str';
    }
    final rawDist =
        data['distance'] ?? data['trip_distance'] ?? data['distance_km'];
    if (rawDist != null && rawDist.toString().trim().isNotEmpty) {
      final str = rawDist.toString().trim();
      tripDistance = str.contains('km') ? str : '$str km';
    }

    final rider = data['rider'] is Map
        ? Map<String, dynamic>.from(data['rider'] as Map)
        : <String, dynamic>{};
    riderName = (data['rider_name'] ??
            rider['full_name'] ??
            rider['name'] ??
            riderName)
        .toString();
    if (riderName.trim().isNotEmpty) {
      riderInitial = riderName.trim()[0].toUpperCase();
    }
    riderRating =
        (data['rider_rating'] ?? rider['rating'] ?? riderRating).toString();
    riderTrips = int.tryParse(
          (data['rider_trips'] ?? rider['trips_count'] ?? riderTrips)
              .toString(),
        ) ??
        riderTrips;

    pickupAddress = (data['pickup_address'] ??
            data['pickup_location'] ??
            data['pickup'] ??
            pickupAddress)
        .toString();
    pickupMeta = (data['pickup_meta'] ??
            data['pickup_eta'] ??
            data['pickup_distance'] ??
            pickupMeta)
        .toString();
    dropoffAddress = (data['dropoff_address'] ??
            data['drop_address'] ??
            data['dropoff'] ??
            dropoffAddress)
        .toString();
    dropoffMeta = (data['dropoff_meta'] ??
            data['dropoff_eta'] ??
            data['dropoff_distance'] ??
            dropoffMeta)
        .toString();

    final rawTimeout =
        data['countdown_seconds'] ?? data['timeout'] ?? data['expires_in'];
    if (rawTimeout != null) {
      final parsedTimeout = int.tryParse(rawTimeout.toString());
      if (parsedTimeout != null && parsedTimeout > 0) {
        _requestTotalSeconds = parsedTimeout;
        _requestSecondsLeft = parsedTimeout;
      }
    }

    notifyListeners();

    if (pickupAddress.trim().isEmpty || fare == '₹0') {
      _hydrateFromPendingRequests();
    }
  }

  Future<void> _hydrateFromPendingRequests() async {
    try {
      final requests = await _repo.getRideRequests();
      if (requests.isEmpty) return;
      Map<String, dynamic> match = requests.first;
      if (rideId != null) {
        match = requests.firstWhere(
          (r) =>
              int.tryParse((r['id'] ?? r['ride_id'] ?? '').toString()) ==
              rideId,
          orElse: () => requests.first,
        );
      }
      if (match.isNotEmpty) {
        // Avoid infinite loop if API also lacks pickupAddress
        final hasAddress = (match['pickup_address'] ??
                match['pickup_location'] ??
                match['pickup'] ??
                '')
            .toString()
            .trim()
            .isNotEmpty;
        if (hasAddress) {
          initFromRideData(match);
        }
      }
    } catch (_) {}
  }

  String get formattedFreeWait {
    final mins = (_freeWaitSecondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_freeWaitSecondsLeft % 60).toString().padLeft(2, '0');
    return '$mins:$secs free wait';
  }

  void startRequestCountdown({required VoidCallback onExpired}) {
    _requestTimer?.cancel();
    _requestSecondsLeft = _requestTotalSeconds;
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

  Future<void> acceptRide() async {
    if (_isBusy) return;
    _requestTimer?.cancel();
    _isBusy = true;
    notifyListeners();

    try {
      if (rideId != null) {
        final res = await _repo.acceptRide(rideId!);
        initFromRideData(res);
      }
      _stage = TripStage.navigateToPickup;
    } catch (e) {
      _pinError = WebAPIService.extractErrorMessage(e);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void declineRide(BuildContext context) {
    _requestTimer?.cancel();
    Navigator.of(context).pop();
  }

  Future<void> markArrived() async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();

    try {
      if (rideId != null) {
        await _repo.markArrived(rideId!);
      }
      _stage = TripStage.arrivedAtPickup;
      _pin = '';
      _pinError = null;
      _startFreeWaitTimer();
    } catch (e) {
      _pinError = WebAPIService.extractErrorMessage(e);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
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

  Future<void> startTrip() async {
    if (_isBusy) return;
    if (_pin.length < pinLength) {
      _pinError = 'Enter the 4-digit PIN from rider to start the trip';
      notifyListeners();
      return;
    }

    _isBusy = true;
    _pinError = null;
    notifyListeners();

    try {
      if (rideId != null) {
        await _repo.startRide(rideId!, ridePin: _pin);
      }
      _waitTimer?.cancel();
      _stage = TripStage.tripInProgress;
    } catch (e) {
      _pinError = WebAPIService.extractErrorMessage(e);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void openChat(BuildContext context) {
    Navigator.pushNamed(
      context,
      ChatWithRiderScreen.routeName,
      arguments: {
        'rideId': rideId,
        'riderName': riderName,
        'pickupLabel': pickupAddress,
      },
    );
  }

  void cancelTrip(BuildContext context) {
    Navigator.pushNamed(
      context,
      CancelTripScreen.routeName,
      arguments: {
        'rideId': rideId,
      },
    );
  }

  Future<void> endTrip(BuildContext context) async {
    if (_isBusy) return;
    _requestTimer?.cancel();
    _waitTimer?.cancel();
    _isBusy = true;
    notifyListeners();

    Map<String, dynamic> completedData = {};
    try {
      if (rideId != null) {
        completedData = await _repo.completeRide(rideId!);
      }
      _isBusy = false;
      notifyListeners();

      if (!context.mounted) return;
      Navigator.pushNamed(
        context,
        CollectPaymentScreen.routeName,
        arguments: {
          ...completedData,
          'routeSummary': '$pickupAddress to $dropoffAddress',
          'riderFirstName': riderName,
          'totalCollectAmount': completedData['fare'] ?? fare,
          'yourEarnings': completedData['driver_earning'] ?? estimatedEarning,
        },
      );
    } catch (e) {
      _isBusy = false;
      notifyListeners();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
