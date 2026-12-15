import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/view/rate_rider.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class CollectPaymentViewModel extends ViewModel {
  String routeSummary = '';
  String totalCollectAmount = '₹0';
  String riderFirstName = 'Rider';
  String tripFare = '₹0.00';
  String bookingFee = '₹0.00';
  String taxesAndGst = '₹0.00';
  String commission = '₹0.00';
  String yourEarnings = '₹0.00';

  void onCollectCash(BuildContext context) {
    Navigator.pushNamed(context, RateRiderScreen.routeName);
  }
}
