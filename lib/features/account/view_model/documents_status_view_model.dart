import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class ProfileDocumentStatus {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isValid;

  const ProfileDocumentStatus({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isValid,
  });

  ProfileDocumentStatus copyWith({
    String? subtitle,
    bool? isValid,
  }) {
    return ProfileDocumentStatus(
      id: id,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon,
      isValid: isValid ?? this.isValid,
    );
  }
}

class DocumentsStatusViewModel extends ViewModel {
  final ImagePicker _picker = ImagePicker();

  final List<ProfileDocumentStatus> _documents = [
    const ProfileDocumentStatus(
      id: 'dl',
      title: 'Driving licence',
      subtitle: 'Valid till 14 Aug 2031',
      icon: Icons.description_outlined,
      isValid: true,
    ),
    const ProfileDocumentStatus(
      id: 'rc',
      title: 'Vehicle RC',
      subtitle: 'Valid till 02 Mar 2034',
      icon: Icons.description_outlined,
      isValid: true,
    ),
    const ProfileDocumentStatus(
      id: 'insurance',
      title: 'Vehicle insurance',
      subtitle: 'Expires in 11 days',
      icon: Icons.verified_user_outlined,
      isValid: false,
    ),
    const ProfileDocumentStatus(
      id: 'pollution',
      title: 'Pollution certificate',
      subtitle: 'Valid till 20 Jun 2027',
      icon: Icons.description_outlined,
      isValid: true,
    ),
    const ProfileDocumentStatus(
      id: 'aadhaar',
      title: 'Aadhaar / ID proof',
      subtitle: 'Verified',
      icon: Icons.person_outline_rounded,
      isValid: true,
    ),
  ];

  List<ProfileDocumentStatus> get documents => List.unmodifiable(_documents);

  Future<void> updateDocument(
    BuildContext context,
    String id,
    ImageSource source,
  ) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked == null) return;

      final index = _documents.indexWhere((d) => d.id == id);
      if (index != -1) {
        _documents[index] = _documents[index].copyWith(
          subtitle: 'Updated · Under review',
          isValid: true,
        );
        notifyListeners();
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document uploaded successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }
}
