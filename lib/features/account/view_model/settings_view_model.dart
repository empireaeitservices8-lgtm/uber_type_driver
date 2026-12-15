import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/repo/settings_repo.dart';
import 'package:uber_type_driver/features/onboarding/view/onboarding.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class SettingsViewModel extends ViewModel {
  static const List<String> languages = [
    'English',
    'Malayalam',
    'Hindi',
    'Tamil',
  ];
  static const List<String> navApps = ['XLIV GO Maps', 'Google Maps', 'Waze'];

  final SettingsRepo _repo = SettingsRepo();

  bool _rideRequestSound = true;
  bool _nightMode = false;
  bool _autoNavigation = true;
  String _selectedLanguage = 'English';
  String _selectedNavApp = 'XLIV GO Maps';

  bool get rideRequestSound => _rideRequestSound;
  bool get nightMode => _nightMode;
  bool get autoNavigation => _autoNavigation;
  String get selectedLanguage => _selectedLanguage;
  String get selectedNavApp => _selectedNavApp;

  Future<void> loadSettings() async {
    try {
      final data = await _repo.getSettings();
      if (data['ride_request_sound'] is bool) {
        _rideRequestSound = data['ride_request_sound'] as bool;
      }
      if (data['night_mode'] is bool) {
        _nightMode = data['night_mode'] as bool;
      }
      if (data['auto_navigation'] is bool) {
        _autoNavigation = data['auto_navigation'] as bool;
      }
      final lang = data['language']?.toString().trim();
      if (lang != null && lang.isNotEmpty) {
        _selectedLanguage = lang;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _syncSettings() async {
    try {
      await _repo.updateSettings(
        rideRequestSound: _rideRequestSound,
        nightMode: _nightMode,
        autoNavigation: _autoNavigation,
        language: _selectedLanguage,
      );
    } catch (_) {}
  }

  void setRideRequestSound(bool value) {
    _rideRequestSound = value;
    notifyListeners();
    _syncSettings();
  }

  void setNightMode(bool value) {
    _nightMode = value;
    notifyListeners();
    _syncSettings();
  }

  void setAutoNavigation(bool value) {
    _autoNavigation = value;
    notifyListeners();
    _syncSettings();
  }

  void setLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
    _syncSettings();
  }

  void setNavApp(String app) {
    _selectedNavApp = app;
    notifyListeners();
  }

  Future<void> logout(BuildContext context) async {
    final confirmed = await showLogoutConfirmationDialog(context);
    if (!confirmed || !context.mounted) return;

    try {
      await _repo.logout();
    } catch (_) {}
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      OnboardingScreen.routeName,
      (route) => false,
    );
  }
}
