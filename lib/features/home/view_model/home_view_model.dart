import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/home/repo/home_repo.dart';
import 'package:uber_type_driver/features/trip/view/trip.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class HomeViewModel extends ViewModel {
  final HomeRepo _repo = HomeRepo();

  bool _isOnline = false;
  bool _hasUnreadNotifications = false;
  bool _isUpdatingStatus = false;
  bool _isOpeningRide = false;
  Timer? _ridePollTimer;

  int tripsToday = 0;
  String onlineHours = '0h';
  double rating = 0.0;
  String todayEarnings = '₹0';
  String demandAlert = '';

  bool get isOnline => _isOnline;
  bool get hasUnreadNotifications => _hasUnreadNotifications;
  bool get isUpdatingStatus => _isUpdatingStatus;

  Future<void> loadHome() async {
    try {
      final data = await _repo.getHome();
      if (data['is_online'] is bool) {
        _isOnline = data['is_online'] as bool;
      }
      if (data['trips_today'] != null) {
        tripsToday = int.tryParse(data['trips_today'].toString()) ?? tripsToday;
      }
      if (data['online_hours'] != null) {
        final rawHours = data['online_hours'].toString();
        onlineHours = rawHours.endsWith('h') ? rawHours : '${rawHours}h';
      }
      if (data['rating'] != null) {
        rating = double.tryParse(data['rating'].toString()) ?? rating;
      }
      final rawEarnings =
          data['today_earnings'] ?? data['earnings_today'] ?? data['earnings'];
      if (rawEarnings != null) {
        final str = rawEarnings.toString();
        todayEarnings = str.startsWith('₹') ? str : '₹$str';
      }
      if (data['demand_alert'] != null) {
        demandAlert = data['demand_alert'].toString();
      }
      if (data['has_unread_notifications'] is bool) {
        _hasUnreadNotifications = data['has_unread_notifications'] as bool;
      } else if (data['unread_count'] != null) {
        final unread = int.tryParse(data['unread_count'].toString()) ?? 0;
        _hasUnreadNotifications = unread > 0;
      }
      notifyListeners();
    } catch (_) {
      // Keep default values if home endpoint fails.
    }
  }

  Future<void> goOnline(BuildContext context) async {
    if (_isOnline || _isUpdatingStatus) return;
    _isUpdatingStatus = true;
    notifyListeners();

    try {
      await _repo.updateDriverStatus(
        isOnline: true,
        latitude: '11.258800',
        longitude: '75.780400',
      );
      _isOnline = true;
      _isUpdatingStatus = false;
      notifyListeners();
      if (context.mounted) {
        _startPollingRideRequests(context);
      }
    } catch (e) {
      _isUpdatingStatus = false;
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(WebAPIService.extractErrorMessage(e)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> goOffline({BuildContext? context}) async {
    _ridePollTimer?.cancel();
    if (!_isOnline || _isUpdatingStatus) return;
    _isUpdatingStatus = true;
    notifyListeners();

    try {
      await _repo.updateDriverStatus(
        isOnline: false,
        latitude: '11.258800',
        longitude: '75.780400',
      );
      _isOnline = false;
    } catch (e) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(WebAPIService.extractErrorMessage(e)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  Future<void> toggleOnlineStatus(BuildContext context) async {
    if (_isOnline) {
      await goOffline(context: context);
    } else {
      await goOnline(context);
    }
  }

  void _startPollingRideRequests(BuildContext context) {
    _ridePollTimer?.cancel();
    _checkIncomingRides(context);
    _ridePollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!_isOnline || !context.mounted) {
        _ridePollTimer?.cancel();
        return;
      }
      _checkIncomingRides(context);
    });
  }

  Future<void> _checkIncomingRides(BuildContext context) async {
    if (_isOpeningRide || !_isOnline) return;
    try {
      final requests = await _repo.getRideRequests();
      if (requests.isNotEmpty && context.mounted && _isOnline) {
        await openIncomingRide(context, rideData: requests.first);
      }
    } catch (_) {}
  }

  Future<void> createAndOpenRideRequest(BuildContext context) async {
    try {
      final created = await _repo.createRideRequest();
      if (!context.mounted) return;
      await openIncomingRide(context, rideData: created);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> openIncomingRide(
    BuildContext context, {
    Map<String, dynamic>? rideData,
  }) async {
    if (_isOpeningRide || !context.mounted) return;
    _isOpeningRide = true;
    _ridePollTimer?.cancel();
    try {
      await Navigator.pushNamed(
        context,
        TripScreen.routeName,
        arguments: rideData,
      );
    } finally {
      _isOpeningRide = false;
      if (_isOnline && context.mounted) {
        await loadHome();
        if (context.mounted && _isOnline) {
          _startPollingRideRequests(context);
        }
      }
    }
  }

  void markNotificationsRead() {
    if (!_hasUnreadNotifications) return;
    _hasUnreadNotifications = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _ridePollTimer?.cancel();
    super.dispose();
  }
}
