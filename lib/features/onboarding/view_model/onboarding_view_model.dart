import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/phone_number/view/phone_number.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class OnboardingViewModel extends ViewModel {
  void onStartEarning(BuildContext context) {
    Navigator.pushNamed(context, PhoneNumberScreen.routeName);
  }

  void onLoginTap(BuildContext context) {
    Navigator.pushNamed(context, PhoneNumberScreen.routeName);
  }
}
