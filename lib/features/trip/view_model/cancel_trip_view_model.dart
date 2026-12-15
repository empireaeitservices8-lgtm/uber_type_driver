import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/features/trip/repo/cancel_trip_repo.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class CancelTripViewModel extends ViewModel {
  static const List<String> cancelReasons = [
    'Rider is not at pickup',
    'Rider asked to cancel',
    'Vehicle issue',
    'Pickup too far',
    'Other reason',
  ];

  final CancelTripRepo _repo = CancelTripRepo();

  int? rideId;
  String _selectedReason = 'Rider asked to cancel';
  bool _isCancelling = false;

  String get selectedReason => _selectedReason;
  bool get isCancelling => _isCancelling;

  void init({int? rideId}) {
    this.rideId = rideId;
  }

  void selectReason(String reason) {
    if (_selectedReason == reason) return;
    _selectedReason = reason;
    notifyListeners();
  }

  void onContinueTrip(BuildContext context) {
    Navigator.of(context).pop();
  }

  Future<void> onConfirmCancel(BuildContext context) async {
    if (_isCancelling) return;
    _isCancelling = true;
    notifyListeners();

    try {
      if (rideId != null) {
        await _repo.cancelRide(rideId!, reason: _selectedReason);
      }
      _isCancelling = false;
      notifyListeners();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Trip cancelled: $_selectedReason'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        DashboardScreen.routeName,
        (route) => false,
      );
    } catch (e) {
      _isCancelling = false;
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
}
