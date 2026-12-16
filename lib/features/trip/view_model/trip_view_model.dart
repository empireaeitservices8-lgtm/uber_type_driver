import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/repo/trip_repo.dart';
import 'package:uber_type_driver/features/trip/view/cancel_trip.dart';
import 'package:uber_type_driver/features/trip/view/chat_with_rider.dart';
import 'package:uber_type_driver/features/trip/view/collect_payment.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:url_launcher/url_launcher.dart';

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
  String? _requestError;
  bool _isBusy = false;
  bool _isDeclining = false;

  Timer? _requestTimer;
  Timer? _waitTimer;

  int? rideId;
  String status = '';
  String vehicleCategory = '';
  String paymentMethod = '';
  String fare = '₹0';
  String estimatedEarning = '₹0';
  String tripDistance = '0 km';
  String durationText = '';
  String riderName = '';
  String riderPhone = '';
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
  String? get requestError => _requestError;
  bool get isBusy => _isBusy;
  bool get isDeclining => _isDeclining;

  static String _formatPaymentMethod(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return '';
    if (lower == 'cash') return 'Cash payment';
    if (lower == 'wallet') return 'Wallet payment';
    if (lower == 'upi') return 'UPI payment';
    if (lower == 'card') return 'Card payment';
    return raw.trim()[0].toUpperCase() + raw.trim().substring(1);
  }

  void initFromRideData(Map<String, dynamic>? data) {
    if (data == null) return;
    final rawId = data['id'] ?? data['ride_id'];
    if (rawId != null) {
      rideId = int.tryParse(rawId.toString()) ?? rideId;
    }
    if (data['status'] != null) {
      status = data['status'].toString();
    }
    vehicleCategory = (data['category'] ??
            data['vehicle_category'] ??
            data['vehicle_type'] ??
            (vehicleCategory.isNotEmpty ? vehicleCategory : 'XLIV GO Ride'))
        .toString();
    final rawPayment = data['payment_method_type'] ??
        data['payment_method'] ??
        data['payment_type'];
    if (rawPayment != null && rawPayment.toString().trim().isNotEmpty) {
      paymentMethod = _formatPaymentMethod(rawPayment.toString());
    }

    final rawFare = data['total_fare'] ??
        data['fare'] ??
        data['estimated_fare'] ??
        data['amount'];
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
        data['distance_km'] ?? data['distance'] ?? data['trip_distance'];
    if (rawDist != null && rawDist.toString().trim().isNotEmpty) {
      final str = rawDist.toString().trim();
      tripDistance = str.contains('km') ? str : '$str km';
    }
    final rawDuration = data['duration_min'] ?? data['duration'];
    if (rawDuration != null && rawDuration.toString().trim().isNotEmpty) {
      final str = rawDuration.toString().trim();
      durationText = str.contains('min') ? str : '$str min';
    }

    final rider = data['rider'] is Map
        ? Map<String, dynamic>.from(data['rider'] as Map)
        : <String, dynamic>{};
    riderName = (data['rider_name'] ??
            rider['full_name'] ??
            rider['name'] ??
            riderName)
        .toString();
    riderPhone = (data['rider_phone'] ??
            rider['phone_number'] ??
            rider['phone'] ??
            riderPhone)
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
    final rawDropMeta = data['dropoff_meta'] ??
        data['dropoff_eta'] ??
        data['dropoff_distance'];
    if (rawDropMeta != null && rawDropMeta.toString().trim().isNotEmpty) {
      dropoffMeta = rawDropMeta.toString();
    } else if (tripDistance != '0 km' || durationText.isNotEmpty) {
      dropoffMeta = [
        if (tripDistance != '0 km') tripDistance,
        if (durationText.isNotEmpty) durationText,
      ].join(' · ');
    }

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

  Future<void> acceptRide(BuildContext context) async {
    if (_isBusy) return;
    _requestTimer?.cancel();
    _requestError = null;
    _isBusy = true;
    notifyListeners();

    try {
      if (rideId == null) {
        await _hydrateFromPendingRequests();
      }
      if (rideId == null) {
        throw Exception('Ride ID is missing. Unable to accept this ride.');
      }

      final res = await _repo.acceptRide(rideId!);
      initFromRideData(res);
      _stage = TripStage.navigateToPickup;
    } catch (e) {
      _requestError = WebAPIService.extractErrorMessage(e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_requestError!),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> declineRide(BuildContext context) async {
    if (_isBusy || _isDeclining) return;
    _requestTimer?.cancel();
    _requestError = null;
    _isDeclining = true;
    notifyListeners();

    try {
      if (rideId == null) {
        await _hydrateFromPendingRequests();
      }
      if (rideId != null) {
        final res = await _repo.declineRide(rideId!);
        final msg = res['message']?.toString().trim();
        if (context.mounted && msg != null && msg.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _requestError = WebAPIService.extractErrorMessage(e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_requestError!),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isDeclining = false;
      notifyListeners();
    }
  }

  Future<void> markArrived(BuildContext context) async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();

    try {
      if (rideId == null) {
        throw Exception('Ride ID is missing. Unable to mark arrived.');
      }
      final res = await _repo.markArrived(rideId!);
      initFromRideData(res);
      _stage = TripStage.arrivedAtPickup;
      _pin = '';
      _pinError = null;
      _startFreeWaitTimer();
    } catch (e) {
      final msg = WebAPIService.extractErrorMessage(e);
      _pinError = msg;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> callRider(BuildContext context) async {
    if (riderPhone.trim().isNotEmpty) {
      final uri = Uri(scheme: 'tel', path: riderPhone.trim());
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    }
    if (!context.mounted) return;
    showQuickActionMessage(
      context,
      riderName.isNotEmpty ? 'Calling $riderName...' : 'Calling rider...',
    );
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

  Future<void> startTrip(BuildContext context) async {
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
      if (rideId == null) {
        throw Exception('Ride ID is missing. Unable to start this trip.');
      }
      final res = await _repo.startRide(rideId!, ridePin: _pin);
      initFromRideData(res);
      _waitTimer?.cancel();
      _stage = TripStage.tripInProgress;
    } catch (e) {
      final msg = WebAPIService.extractErrorMessage(e);
      _pinError = msg;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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

    try {
      if (rideId == null) {
        throw Exception('Ride ID is missing. Unable to complete this trip.');
      }
      final completedData = await _repo.completeRide(rideId!);
      _isBusy = false;
      notifyListeners();

      if (!context.mounted) return;
      Navigator.pushNamed(
        context,
        CollectPaymentScreen.routeName,
        arguments: {
          ...completedData,
          'routeSummary': completedData['route'] ??
              '$pickupAddress to $dropoffAddress',
          'riderFirstName':
              completedData['rider_name'] ?? riderName,
          'totalCollectAmount': completedData['total_fare'] ??
              completedData['fare'] ??
              fare,
          'yourEarnings': completedData['driver_earning'] ?? estimatedEarning,
          'paymentMethodFallback': paymentMethod,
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
