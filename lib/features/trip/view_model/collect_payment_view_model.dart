import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/view/rate_rider.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class CollectPaymentViewModel extends ViewModel {
  String routeSummary = '';
  String totalCollectAmount = '₹0';
  String riderFirstName = 'Rider';
  String paymentMethod = 'Cash payment';
  String completionMessage = '';
  String tripFare = '₹0.00';
  String bookingFee = '₹0.00';
  String taxesAndGst = '₹0.00';
  String commission = '₹0.00';
  String yourEarnings = '₹0.00';
  bool isCashPayment = true;

  static String _formatRupees(dynamic raw, {bool negative = false}) {
    if (raw == null) return '₹0.00';
    final s = raw.toString().trim();
    if (s.isEmpty) return '₹0.00';
    final stripped = s.replaceFirst(RegExp(r'^[+-]?₹?'), '');
    final prefix = negative ? '-₹' : '₹';
    return '$prefix$stripped';
  }

  void initFromCompletedData(Map<String, dynamic>? data) {
    if (data == null) return;

    final rawRoute = data['route'] ?? data['routeSummary'];
    if (rawRoute != null && rawRoute.toString().trim().isNotEmpty) {
      routeSummary = rawRoute.toString().trim();
    }

    final rawRider = data['rider_name'] ?? data['riderFirstName'];
    if (rawRider != null && rawRider.toString().trim().isNotEmpty) {
      riderFirstName = rawRider.toString().trim();
    }

    if (data['message'] != null && data['message'].toString().trim().isNotEmpty) {
      completionMessage = data['message'].toString().trim();
    }

    final rawPayment =
        data['payment_method'] ?? data['paymentMethodFallback'] ?? '';
    if (rawPayment.toString().trim().isNotEmpty) {
      paymentMethod = rawPayment
          .toString()
          .trim()
          .replaceAll(RegExp(r'zipo', caseSensitive: false), 'XLIV GO');
      final lower = paymentMethod.toLowerCase();
      isCashPayment = lower.contains('cash');
    }

    final rawTotal =
        data['total_fare'] ?? data['fare'] ?? data['totalCollectAmount'];
    if (rawTotal != null) {
      totalCollectAmount = _formatRupees(rawTotal);
    }

    final breakdown = data['fare_breakdown'] is Map
        ? Map<String, dynamic>.from(data['fare_breakdown'] as Map)
        : data;

    if (breakdown['trip_fare'] != null) {
      tripFare = _formatRupees(breakdown['trip_fare']);
    }
    if (breakdown['booking_fee'] != null) {
      bookingFee = _formatRupees(breakdown['booking_fee']);
    }
    if (breakdown['taxes_gst'] != null || breakdown['taxes'] != null) {
      taxesAndGst =
          _formatRupees(breakdown['taxes_gst'] ?? breakdown['taxes']);
    }
    if (breakdown['commission'] != null) {
      commission = _formatRupees(breakdown['commission'], negative: true);
    }
    final rawEarnings = breakdown['your_earnings'] ??
        breakdown['driver_earning'] ??
        data['yourEarnings'];
    if (rawEarnings != null) {
      yourEarnings = _formatRupees(rawEarnings);
    }

    notifyListeners();
  }

  void onCollectCash(BuildContext context) {
    Navigator.pushNamed(
      context,
      RateRiderScreen.routeName,
      arguments: {
        'riderName': riderFirstName,
      },
    );
  }
}
