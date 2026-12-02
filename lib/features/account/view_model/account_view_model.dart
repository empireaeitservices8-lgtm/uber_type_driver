import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/view/bank_details.dart';
import 'package:uber_type_driver/features/account/view/documents_status.dart';
import 'package:uber_type_driver/features/account/view/edit_profile.dart';
import 'package:uber_type_driver/features/account/view/help_center.dart';
import 'package:uber_type_driver/features/account/view/profile_vehicle_details.dart';
import 'package:uber_type_driver/features/account/view/ratings.dart';
import 'package:uber_type_driver/features/account/view/refer_a_driver.dart';
import 'package:uber_type_driver/features/account/view/safety_toolkit.dart';
import 'package:uber_type_driver/features/account/view/settings.dart';
import 'package:uber_type_driver/features/earnings/view/earnings.dart';
import 'package:uber_type_driver/features/earnings/view/incentives.dart';
import 'package:uber_type_driver/features/earnings/view/wallet_payouts.dart';
import 'package:uber_type_driver/features/onboarding/view/onboarding.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class AccountViewModel extends ViewModel {
  final String driverName = 'Daniel Kurian';
  final String driverInitial = 'D';
  final String rating = '4.92';
  final String totalTrips = '1,240 trips';
  final String questSummary = '14 of 20 trips · ₹1,500 bonus';

  void openEditProfile(BuildContext context) {
    Navigator.pushNamed(context, EditProfileScreen.routeName);
  }

  void openRatings(BuildContext context) {
    Navigator.pushNamed(context, RatingsScreen.routeName);
  }

  void openDocuments(BuildContext context) {
    Navigator.pushNamed(context, DocumentsStatusScreen.routeName);
  }

  void openWallet(BuildContext context) {
    Navigator.pushNamed(context, WalletPayoutsScreen.routeName);
  }

  void openEarnings(BuildContext context) {
    Navigator.pushNamed(context, EarningsScreen.routeName);
  }

  void openWeeklyQuest(BuildContext context) {
    Navigator.pushNamed(context, IncentivesScreen.routeName);
  }

  void openVehicleDetails(BuildContext context) {
    Navigator.pushNamed(context, ProfileVehicleDetailsScreen.routeName);
  }

  void openBankDetails(BuildContext context) {
    Navigator.pushNamed(context, BankDetailsScreen.routeName);
  }

  void openSafetyToolkit(BuildContext context) {
    Navigator.pushNamed(context, SafetyToolkitScreen.routeName);
  }

  void openReferADriver(BuildContext context) {
    Navigator.pushNamed(context, ReferADriverScreen.routeName);
  }

  void openHelpCenter(BuildContext context) {
    Navigator.pushNamed(context, HelpCenterScreen.routeName);
  }

  void openSettings(BuildContext context) {
    Navigator.pushNamed(context, SettingsScreen.routeName);
  }

  void logout(BuildContext context) {
    Navigator.pushNamed(context, OnboardingScreen.routeName);
  }
}
