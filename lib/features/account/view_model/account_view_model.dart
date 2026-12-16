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
import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/account/repo/account_repo.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class AccountViewModel extends ViewModel {
  final AccountRepo _repo = AccountRepo();

  String _driverName = '';
  String _rating = '0.0';
  String _totalTrips = '0 trips';
  String _questSummary = 'View weekly incentives';
  bool _isLoggingOut = false;

  String get driverName => _driverName.isEmpty ? 'Driver' : _driverName;
  String get driverInitial {
    final trimmed = _driverName.trim();
    if (trimmed.isEmpty) return 'D';
    return trimmed[0].toUpperCase();
  }

  String get rating => _rating;
  String get totalTrips => _totalTrips;
  String get questSummary => _questSummary;
  bool get isLoggingOut => _isLoggingOut;

  Future<void> loadProfile() async {
    final cachedName = await SpHelper.getString(sp_keys.keyUserName);
    if (cachedName != null && cachedName.trim().isNotEmpty) {
      _driverName = cachedName.trim();
      notifyListeners();
    }

    try {
      final profile = await _repo.getProfile();
      final name = profile['full_name']?.toString().trim() ??
          profile['name']?.toString().trim();
      if (name != null && name.isNotEmpty) {
        _driverName = name;
      }
      final ratingVal =
          (profile['rating'] ?? profile['average_rating'])?.toString().trim();
      if (ratingVal != null && ratingVal.isNotEmpty) {
        _rating = ratingVal;
      }
      final tripsVal = profile['total_trips'] ?? profile['trips_count'];
      if (tripsVal != null) {
        _totalTrips = '$tripsVal trips';
      }
      final questVal =
          (profile['quest_summary'] ?? profile['weekly_quest_summary'])
              ?.toString()
              .trim();
      if (questVal != null && questVal.isNotEmpty) {
        _questSummary = questVal;
      }
      notifyListeners();
    } catch (_) {
      // Keep cached values if profile endpoint is unavailable.
    }
  }

  Future<void> openEditProfile(BuildContext context) async {
    final updated = await Navigator.pushNamed(
      context,
      EditProfileScreen.routeName,
    );
    if (updated == true) {
      await loadProfile();
    }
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

  Future<void> logout(BuildContext context) async {
    if (_isLoggingOut) return;
    final confirmed = await showLogoutConfirmationDialog(context);
    if (!confirmed || !context.mounted) return;

    _isLoggingOut = true;
    notifyListeners();

    try {
      await _repo.logout();
    } catch (_) {
      // Even if remote logout fails, local session is already cleared in repo.
    } finally {
      _isLoggingOut = false;
      notifyListeners();
    }

    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      OnboardingScreen.routeName,
      (route) => false,
    );
  }
}
