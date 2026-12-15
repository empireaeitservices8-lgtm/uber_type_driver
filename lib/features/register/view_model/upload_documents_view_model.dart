import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uber_type_driver/features/register/view/vehicle_details.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/register/repo/upload_documents_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class DriverDocumentItem {
  final String id;
  final String title;
  final IconData icon;
  final bool isUploaded;
  final String statusText;
  final String? filePath;
  final String? fileName;
  final bool isImage;

  const DriverDocumentItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.isUploaded,
    required this.statusText,
    this.filePath,
    this.fileName,
    this.isImage = false,
  });

  DriverDocumentItem copyWith({
    bool? isUploaded,
    String? statusText,
    String? filePath,
    String? fileName,
    bool? isImage,
  }) {
    return DriverDocumentItem(
      id: id,
      title: title,
      icon: icon,
      isUploaded: isUploaded ?? this.isUploaded,
      statusText: statusText ?? this.statusText,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      isImage: isImage ?? this.isImage,
    );
  }
}

class UploadDocumentsViewModel extends ViewModel {
  final UploadDocumentsRepo _repo = UploadDocumentsRepo();
  final ImagePicker _imagePicker = ImagePicker();

  final List<DriverDocumentItem> _documents = [
    const DriverDocumentItem(
      id: 'driving_licence',
      title: 'Driving licence',
      icon: Icons.description_outlined,
      isUploaded: false,
      statusText: 'Required',
    ),
    const DriverDocumentItem(
      id: 'vehicle_rc',
      title: 'Vehicle RC',
      icon: Icons.description_outlined,
      isUploaded: false,
      statusText: 'Required',
    ),
    const DriverDocumentItem(
      id: 'vehicle_insurance',
      title: 'Vehicle insurance',
      icon: Icons.verified_user_outlined,
      isUploaded: false,
      statusText: 'Required',
    ),
    const DriverDocumentItem(
      id: 'aadhaar_id',
      title: 'Aadhaar / ID proof',
      icon: Icons.person_outline_rounded,
      isUploaded: false,
      statusText: 'Required',
    ),
    const DriverDocumentItem(
      id: 'profile_photo',
      title: 'Profile photo',
      icon: Icons.camera_alt_outlined,
      isUploaded: false,
      statusText: 'Required',
    ),
  ];

  String? _errorMessage;
  bool _isUploading = false;

  List<DriverDocumentItem> get documents => List.unmodifiable(_documents);
  String? get errorMessage => _errorMessage;
  bool get isUploading => _isUploading;
  bool get allUploaded => _documents.every((doc) => doc.isUploaded);

  Future<void> loadDocuments() async {
    try {
      final remoteDocs = await _repo.getDocuments();
      for (final item in remoteDocs) {
        final docType = item['doc_type']?.toString();
        if (docType == null) continue;
        final index = _documents.indexWhere((d) => d.id == docType);
        if (index == -1) continue;

        final status = (item['status'] ?? '').toString().trim().toLowerCase();
        final validTill = (item['valid_till'] ?? '').toString().trim();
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
        } else if (status == 'required' ||
            status == 'not_uploaded' ||
            status == 'missing' ||
            status == 'none' ||
            status == 'unsubmitted') {
          uploaded = false;
        } else if (status == 'uploaded' ||
            status == 'verified' ||
            status == 'approved' ||
            status == 'valid' ||
            status == 'under_review' ||
            status == 'submitted') {
          uploaded = true;
        } else {
          uploaded = fileUrl.isNotEmpty || validTill.isNotEmpty;
        }

        if (uploaded) {
          _documents[index] = _documents[index].copyWith(
            isUploaded: true,
            statusText: validTill.isNotEmpty
                ? 'Uploaded · Valid till $validTill'
                : 'Uploaded',
          );
        } else {
          _documents[index] = _documents[index].copyWith(
            isUploaded: false,
            statusText: 'Required',
          );
        }
      }
      notifyListeners();
    } catch (_) {
      // Keep default 'Required' state if driver has no uploaded documents yet.
    }
  }

  Future<bool> pickDocumentImage(String id, ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return false;

      return await _submitDocumentToApi(
        id,
        filePath: picked.path,
        fileName: picked.name,
        isImage: true,
        statusText: 'Uploaded · Tap to view image',
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> pickDocumentFile(String id) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result == null || result.files.isEmpty) return false;

      final file = result.files.first;
      final path = file.path;
      if (path == null || !File(path).existsSync()) return false;

      final ext = (file.extension ?? '').toLowerCase();
      final isImg = ext == 'jpg' || ext == 'jpeg' || ext == 'png';

      return await _submitDocumentToApi(
        id,
        filePath: path,
        fileName: file.name,
        isImage: isImg,
        statusText: isImg
            ? 'Uploaded · Tap to view image'
            : 'Uploaded · ${file.name}',
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> _submitDocumentToApi(
    String id, {
    required String filePath,
    required String fileName,
    required bool isImage,
    required String statusText,
  }) async {
    _isUploading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final defaultValidTill =
          '${DateTime.now().year + 5}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
      await _repo.uploadDocument(
        docType: id,
        validTill: defaultValidTill,
        filePath: filePath,
        fileName: fileName,
      );
      _updateDocument(
        id,
        filePath: filePath,
        fileName: fileName,
        isImage: isImage,
        statusText: statusText,
      );
      _isUploading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isUploading = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  void _updateDocument(
    String id, {
    required String filePath,
    required String fileName,
    required bool isImage,
    required String statusText,
  }) {
    final index = _documents.indexWhere((doc) => doc.id == id);
    if (index == -1) return;

    _documents[index] = _documents[index].copyWith(
      isUploaded: true,
      filePath: filePath,
      fileName: fileName,
      isImage: isImage,
      statusText: statusText,
    );
    _errorMessage = null;
  }

  void onContinue(BuildContext context) {
    if (!allUploaded) {
      _errorMessage = 'Please upload all required documents to continue';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    notifyListeners();
    Navigator.pushNamed(context, VehicleDetailsScreen.routeName);
  }
}
