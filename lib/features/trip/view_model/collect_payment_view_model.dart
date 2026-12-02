import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/view/rate_rider.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class CollectPaymentViewModel extends ViewModel {
  final String routeSummary = 'Central Mall to Tech Park, Block B';
  final String totalCollectAmount = '₹240';
  final String riderFirstName = 'Alex';
  final String tripFare = '₹210.00';
  final String bookingFee = '₹10.00';
  final String taxesAndGst = '₹20.00';
  final String commission = '-₹36.00';
  final String yourEarnings = '₹204.00';

  void onCollectCash(BuildContext context) {
    Navigator.pushNamed(context, RateRiderScreen.routeName);
  }
}
