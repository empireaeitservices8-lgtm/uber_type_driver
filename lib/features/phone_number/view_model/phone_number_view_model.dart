import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/features/otp_verify/view/otp_verify.dart';
import 'package:uber_type_driver/features/register/view/personal_details.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/phone_number/repo/phone_number_repo.dart';
import 'package:uber_type_driver/helpers/fcm_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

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

  final PhoneNumberRepo _repo = PhoneNumberRepo();
  final TextEditingController phoneController = TextEditingController();

  String _countryCode = '+91';
  String? _errorMessage;
  bool _isSubmitting = false;

  String get countryCode => _countryCode;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;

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

  Future<void> onContinue(BuildContext context) async {
    if (_isSubmitting) return;
    final digits = rawDigits;
    if (digits.length < 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repo.sendOtp(phoneNumber: digits);
      _isSubmitting = false;
      notifyListeners();

      if (!context.mounted) return;
      final formatted = digits.length == 10
          ? '${digits.substring(0, 5)} ${digits.substring(5)}'
          : digits;

      Navigator.pushNamed(
        context,
        OtpVerifyScreen.routeName,
        arguments: OtpVerifyParams(
          countryCode: _countryCode,
          phoneNumber: formatted,
          rawPhoneNumber: digits,
        ),
      );
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
    }
  }

  Future<void> onSocialLogin(BuildContext context, String providerName) async {
    if (_isSubmitting) return;

    final emailCtrl = TextEditingController();
    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Continue with $providerName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: firstNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            TextField(
              controller: lastNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Last name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    final email = emailCtrl.text.trim();
    final firstName = firstNameCtrl.text.trim();
    final lastName = lastNameCtrl.text.trim();
    emailCtrl.dispose();
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();

    if (confirmed != true || email.isEmpty) return;

    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    try {
      final fcmToken = await FcmHelper.getFcmToken();
      final res = await _repo.socialLogin(
        provider: providerName.toLowerCase(),
        email: email,
        firstName: firstName,
        lastName: lastName,
        fcmToken: fcmToken,
      );
      _isSubmitting = false;
      notifyListeners();

      if (!context.mounted) return;
      final nextStep = res['next_step']?.toString().trim().toLowerCase();
      final bool isRegistrationIncomplete;
      if (nextStep == 'register' || nextStep == 'onboarding') {
        isRegistrationIncomplete = true;
      } else if (nextStep == 'dashboard' || nextStep == 'home') {
        isRegistrationIncomplete = false;
      } else if (res['onboarding_completed'] is bool) {
        isRegistrationIncomplete = !(res['onboarding_completed'] as bool);
      } else if (res['is_profile_complete'] is bool) {
        isRegistrationIncomplete = !(res['is_profile_complete'] as bool);
      } else if (res['is_new_driver'] is bool) {
        isRegistrationIncomplete = res['is_new_driver'] as bool;
      } else if (res['is_new_user'] is bool) {
        isRegistrationIncomplete = res['is_new_user'] as bool;
      } else {
        isRegistrationIncomplete = true;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        !isRegistrationIncomplete
            ? DashboardScreen.routeName
            : PersonalDetailsScreen.routeName,
        (route) => false,
      );
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
