import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/account/repo/documents_status_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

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
  final DocumentsStatusRepo _repo = DocumentsStatusRepo();
  final ImagePicker _picker = ImagePicker();

  final List<ProfileDocumentStatus> _documents = [
    const ProfileDocumentStatus(
      id: 'driving_licence',
      title: 'Driving licence',
      subtitle: 'Not uploaded',
      icon: Icons.description_outlined,
      isValid: false,
    ),
    const ProfileDocumentStatus(
      id: 'vehicle_rc',
      title: 'Vehicle RC',
      subtitle: 'Not uploaded',
      icon: Icons.description_outlined,
      isValid: false,
    ),
    const ProfileDocumentStatus(
      id: 'vehicle_insurance',
      title: 'Vehicle insurance',
      subtitle: 'Not uploaded',
      icon: Icons.verified_user_outlined,
      isValid: false,
    ),
    const ProfileDocumentStatus(
      id: 'pollution_certificate',
      title: 'Pollution certificate',
      subtitle: 'Not uploaded',
      icon: Icons.description_outlined,
      isValid: false,
    ),
    const ProfileDocumentStatus(
      id: 'aadhaar_id',
      title: 'Aadhaar / ID proof',
      subtitle: 'Not uploaded',
      icon: Icons.person_outline_rounded,
      isValid: false,
    ),
  ];

  bool _isUploading = false;

  List<ProfileDocumentStatus> get documents => List.unmodifiable(_documents);
  bool get isUploading => _isUploading;

  Future<void> loadDocuments() async {
    try {
      final remoteDocs = await _repo.getDocuments();
      for (final item in remoteDocs) {
        final docType = item['doc_type']?.toString();
        if (docType == null) continue;
        final index = _documents.indexWhere((d) => d.id == docType);
        final validTill = (item['valid_till'] ?? '').toString().trim();
        final status = (item['status'] ?? '').toString().trim();
        final statusLower = status.toLowerCase();
        final fileUrl = (item['document_file'] ??
                item['file'] ??
                item['file_url'] ??
                item['document_url'] ??
                item['image'] ??
                '')
            .toString()
            .trim();
        final hasDocumentFileKey = item.containsKey('document_file');

        final bool uploaded;
        if (hasDocumentFileKey && fileUrl.isEmpty) {
          uploaded = false;
        } else if (item['is_uploaded'] is bool) {
          uploaded = item['is_uploaded'] as bool;
        } else if (statusLower == 'required' ||
            statusLower == 'not_uploaded' ||
            statusLower == 'missing' ||
            statusLower == 'none' ||
            statusLower == 'unsubmitted') {
          uploaded = false;
        } else if (statusLower == 'uploaded' ||
            statusLower == 'verified' ||
            statusLower == 'approved' ||
            statusLower == 'valid' ||
            statusLower == 'under_review' ||
            statusLower == 'submitted') {
          uploaded = true;
        } else {
          uploaded = fileUrl.isNotEmpty || validTill.isNotEmpty;
        }

        final subtitle = !uploaded
            ? 'Not uploaded'
            : (validTill.isNotEmpty
                ? 'Valid till $validTill'
                : (status.isNotEmpty ? status : 'Uploaded'));
        final isValid = uploaded &&
            statusLower != 'expired' &&
            statusLower != 'rejected';

        if (index != -1) {
          _documents[index] = _documents[index].copyWith(
            subtitle: subtitle,
            isValid: isValid,
          );
        } else {
          _documents.add(
            ProfileDocumentStatus(
              id: docType,
              title: docType.replaceAll('_', ' '),
              subtitle: subtitle,
              icon: Icons.description_outlined,
              isValid: isValid,
            ),
          );
        }
      }
      notifyListeners();
    } catch (_) {
      // Keep default empty status if GET is not available.
    }
  }

  Future<void> updateDocument(
    BuildContext context,
    String id,
    ImageSource source,
  ) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked == null) return;

      _isUploading = true;
      notifyListeners();

      final validTill =
          '${DateTime.now().year + 5}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
      await _repo.uploadDocument(
        docType: id,
        validTill: validTill,
        filePath: picked.path,
        fileName: picked.name,
      );

      final index = _documents.indexWhere((d) => d.id == id);
      if (index != -1) {
        _documents[index] = _documents[index].copyWith(
          subtitle: 'Valid till $validTill',
          isValid: true,
        );
      }

      _isUploading = false;
      notifyListeners();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document uploaded successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      _isUploading = false;
      notifyListeners();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
