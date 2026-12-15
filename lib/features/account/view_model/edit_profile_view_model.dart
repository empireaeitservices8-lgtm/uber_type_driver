import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/account/repo/edit_profile_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;

class EditProfileViewModel extends ViewModel {
  final EditProfileRepo _repo = EditProfileRepo();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  File? _profileImage;
  String? _errorMessage;
  bool _isSaving = false;

  File? get profileImage => _profileImage;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  String get avatarInitial {
    final trimmed = fullNameController.text.trim();
    if (trimmed.isEmpty) return 'D';
    return trimmed[0].toUpperCase();
  }

  Future<void> loadProfile() async {
    final cachedName = await SpHelper.getString(sp_keys.keyUserName);
    final cachedPhone = await SpHelper.getString(sp_keys.keyUseMobile);
    final cachedEmail = await SpHelper.getString(sp_keys.keyEmail);

    if (cachedName != null && cachedName.isNotEmpty) {
      fullNameController.text = cachedName;
    }
    if (cachedPhone != null && cachedPhone.isNotEmpty) {
      phoneController.text = cachedPhone;
    }
    if (cachedEmail != null && cachedEmail.isNotEmpty) {
      emailController.text = cachedEmail;
    }
    notifyListeners();

    try {
      final profile = await _repo.getProfile();
      if (profile['full_name'] != null) {
        fullNameController.text = profile['full_name'].toString();
      }
      if (profile['phone_number'] != null) {
        phoneController.text = profile['phone_number'].toString();
      }
      if (profile['email'] != null) {
        emailController.text = profile['email'].toString();
      }
      if (profile['city'] != null) {
        cityController.text = profile['city'].toString();
      }
      notifyListeners();
    } catch (_) {
      // Keep cached fields if GET profile fails.
    }
  }

  void onFieldChanged(String _) {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        _profileImage = File(picked.path);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> saveProfile(BuildContext context) async {
    if (_isSaving) return;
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
    _isSaving = true;
    notifyListeners();

    try {
      await _repo.updateProfile(
        fullName: name,
        email: email,
        city: city,
      );
      _isSaving = false;
      notifyListeners();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      _isSaving = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    cityController.dispose();
    super.dispose();
  }
}
