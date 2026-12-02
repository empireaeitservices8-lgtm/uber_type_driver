import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/otp_verify/view/otp_verify.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class CountryDialCode {
  final String name;
  final String code;

  const CountryDialCode({required this.name, required this.code});
}

class PhoneNumberViewModel extends ViewModel {
  static const List<CountryDialCode> supportedCountryCodes = [
    CountryDialCode(name: 'India', code: '+91'),
    CountryDialCode(name: 'United States', code: '+1'),
    CountryDialCode(name: 'United Kingdom', code: '+44'),
    CountryDialCode(name: 'United Arab Emirates', code: '+971'),
    CountryDialCode(name: 'Singapore', code: '+65'),
    CountryDialCode(name: 'Australia', code: '+61'),
  ];

  final TextEditingController phoneController = TextEditingController();

  String _countryCode = '+91';
  String? _errorMessage;

  String get countryCode => _countryCode;
  String? get errorMessage => _errorMessage;

  String get rawDigits => phoneController.text.replaceAll(RegExp(r'\D'), '');

  void setCountryCode(String code) {
    if (_countryCode == code) return;
    _countryCode = code;
    notifyListeners();
  }

  void onPhoneChanged(String value) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void onContinue(BuildContext context) {
    final digits = rawDigits;
    if (digits.length < 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    notifyListeners();

    final formatted = digits.length == 10
        ? '${digits.substring(0, 5)} ${digits.substring(5)}'
        : digits;

    Navigator.pushNamed(
      context,
      OtpVerifyScreen.routeName,
      arguments: OtpVerifyParams(
        countryCode: _countryCode,
        phoneNumber: formatted,
      ),
    );
  }

  void onSocialLogin(BuildContext context, String providerName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$providerName sign-in coming soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
