import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class EditProfileViewModel extends ViewModel {
  final TextEditingController fullNameController =
      TextEditingController(text: 'Daniel Kurian');
  final TextEditingController phoneController =
      TextEditingController(text: '+91 98765 43210');
  final TextEditingController emailController =
      TextEditingController(text: 'daniel.k@email.com');
  final TextEditingController cityController =
      TextEditingController(text: 'Kozhikode, Kerala');

  final ImagePicker _picker = ImagePicker();

  File? _profileImage;
  String? _errorMessage;

  File? get profileImage => _profileImage;
  String? get errorMessage => _errorMessage;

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

  Future<void> pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        _profileImage = File(picked.path);
        notifyListeners();
      }
    } catch (_) {}
  }

  void saveProfile(BuildContext context) {
    if (fullNameController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your full name';
      notifyListeners();
      return;
    }
    if (emailController.text.trim().isEmpty ||
        !emailController.text.contains('@')) {
      _errorMessage = 'Please enter a valid email address';
      notifyListeners();
      return;
    }
    if (cityController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your city';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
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
