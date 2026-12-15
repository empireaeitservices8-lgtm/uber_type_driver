import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/features/register/view/upload_documents.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/register/repo/personal_details_repo.dart';
import 'package:uber_type_driver/helpers/fcm_helper.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class PersonalDetailsViewModel extends ViewModel {
  final PersonalDetailsRepo _repo = PersonalDetailsRepo();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController referralCodeController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  File? _profileImage;
  String? _errorMessage;
  bool _isSubmitting = false;

  File? get profileImage => _profileImage;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;

  String get avatarInitial {
    final trimmed = fullNameController.text.trim();
    if (trimmed.isEmpty) return 'D';
    return trimmed[0].toUpperCase();
  }

  void onFieldChanged(String _) {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  Future<void> pickProfileImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked != null) {
        _profileImage = File(picked.path);
        notifyListeners();
      }
    } catch (_) {
      // Ignore picker errors on unsupported platforms/emulators without camera.
    }
  }

  Future<void> onContinue(BuildContext context) async {
    if (_isSubmitting) return;
    final name = fullNameController.text.trim();
    final email = emailController.text.trim();
    final city = cityController.text.trim();

    if (name.isEmpty) {
      _errorMessage = 'Please enter your full name';
      notifyListeners();
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _errorMessage = 'Please enter a valid email address';
      notifyListeners();
      return;
    }
    if (city.isEmpty) {
      _errorMessage = 'Please enter your city';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    try {
      final fcmToken = await FcmHelper.getFcmToken();
      await _repo.completePersonalProfile(
        fullName: name,
        email: email,
        city: city,
        referralCodeUsed: referralCodeController.text.trim(),
        fcmToken: fcmToken,
      );
      _isSubmitting = false;
      notifyListeners();

      if (!context.mounted) return;
      Navigator.pushNamed(context, UploadDocumentsScreen.routeName);
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    cityController.dispose();
    referralCodeController.dispose();
    super.dispose();
  }
}
