import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class CancelTripViewModel extends ViewModel {
  static const List<String> cancelReasons = [
    'Rider is not at pickup',
    'Rider asked to cancel',
    'Vehicle issue',
    'Pickup too far',
    'Other reason',
  ];

  String _selectedReason = 'Rider asked to cancel';

  String get selectedReason => _selectedReason;

  void selectReason(String reason) {
    if (_selectedReason == reason) return;
    _selectedReason = reason;
    notifyListeners();
  }

  void onContinueTrip(BuildContext context) {
    Navigator.of(context).pop();
  }

  void onConfirmCancel(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Trip cancelled: $_selectedReason'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushNamed(context, DashboardScreen.routeName);
  }
}
