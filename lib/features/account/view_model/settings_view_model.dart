import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/onboarding/view/onboarding.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class SettingsViewModel extends ViewModel {
  static const List<String> languages = ['English', 'Malayalam', 'Hindi', 'Tamil'];
  static const List<String> navApps = ['XLIV GO Maps', 'Google Maps', 'Waze'];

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

  void setRideRequestSound(bool value) {
    _rideRequestSound = value;
    notifyListeners();
  }

  void setNightMode(bool value) {
    _nightMode = value;
    notifyListeners();
  }

  void setAutoNavigation(bool value) {
    _autoNavigation = value;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void setNavApp(String app) {
    _selectedNavApp = app;
    notifyListeners();
  }

  void logout(BuildContext context) {
    Navigator.pushNamed(context, OnboardingScreen.routeName);
  }
}
