import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/register/view_model/upload_documents_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class UploadDocumentsScreen extends StatefulWidget {
  static const routeName = '/UploadDocumentsScreen';

  const UploadDocumentsScreen({super.key});

  @override
  State<UploadDocumentsScreen> createState() => _UploadDocumentsScreenState();
}

class _UploadDocumentsScreenState extends State<UploadDocumentsScreen> {
  late final UploadDocumentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = UploadDocumentsViewModel()..loadDocuments();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onCardTap(DriverDocumentItem doc) {
    if (doc.filePath != null && doc.isImage && File(doc.filePath!).existsSync()) {
      _showImagePreviewDialog(doc);
    } else {
      _showUploadSheet(doc);
    }
  }

  void _showImagePreviewDialog(DriverDocumentItem doc) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.82),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: ZipoColors.surfaceLight,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        doc.title,
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: ZipoColors.textDark,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: 420.h,
                      minHeight: 220.h,
                    ),
                    width: double.infinity,
                    color: ZipoColors.surfaceCard,
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4.0,
                      child: Image.file(
                        File(doc.filePath!),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          _showUploadSheet(doc);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ZipoColors.primaryPurple,
                          side: const BorderSide(
                            color: ZipoColors.primaryPurple,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          'Replace',
                          style: TextStyle(
                            color: ZipoColors.primaryPurple,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ZipoColors.primaryPurple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUploadSheet(DriverDocumentItem doc) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZipoColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: ZipoColors.borderLight,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  'Upload ${doc.title}',
                  style: TextStyle(
                    color: ZipoColors.textDark,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: ZipoColors.primaryPurple,
                  ),
                  title: Text(
                    'Take a photo',
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _viewModel.pickDocumentImage(
                      doc.id,
                      ImageSource.camera,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: ZipoColors.primaryPurple,
                  ),
                  title: Text(
                    'Choose from gallery',
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _viewModel.pickDocumentImage(
                      doc.id,
                      ImageSource.gallery,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.upload_file_outlined,
                    color: ZipoColors.primaryPurple,
                  ),
                  title: Text(
                    'Upload PDF / Image file',
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _viewModel.pickDocumentFile(doc.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: ZipoColors.surfaceLight,
          body: SafeArea(
            child: Consumer<UploadDocumentsViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ZipoStepHeader(
                              title: 'Documents',
                              currentStep: 2,
                              totalSteps: 4,
                            ),
                            SizedBox(height: 22.h),
                            ...vm.documents.map(
                              (doc) => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _DocumentCard(
                                  item: doc,
                                  onTap: () => _onCardTap(doc),
                                  onViewTap: doc.filePath != null && doc.isImage
                                      ? () => _showImagePreviewDialog(doc)
                                      : null,
                                ),
                              ),
                            ),
                            if (vm.errorMessage != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                vm.errorMessage!,
                                style: TextStyle(
                                  color: ZipoColors.errorRed,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            SizedBox(height: 16.h),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
                      child: ZipoPrimaryButton(
                        label: 'Continue',
                        onPressed: () => vm.onContinue(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final DriverDocumentItem item;
  final VoidCallback onTap;
  final VoidCallback? onViewTap;

  const _DocumentCard({
    required this.item,
    required this.onTap,
    this.onViewTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool uploaded = item.isUploaded;
    final bool hasImageFile = item.filePath != null &&
        item.isImage &&
        File(item.filePath!).existsSync();
    final Color iconBg =
        uploaded ? ZipoColors.emeraldSoft : ZipoColors.focusedOtpFill;
    final Color iconColor =
        uploaded ? ZipoColors.emerald : ZipoColors.primaryPurple;

    return Material(
      color: ZipoColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: const BorderSide(
          color: ZipoColors.borderLight,
          width: 1.15,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              if (hasImageFile)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.file(
                    File(item.filePath!),
                    width: 46.w,
                    height: 46.w,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    color: iconColor,
                    size: 21.sp,
                  ),
                ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      item.statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: uploaded
                            ? ZipoColors.textMuted
                            : ZipoColors.errorRed,
                        fontSize: 12.5.sp,
                        fontWeight:
                            uploaded ? FontWeight.w400 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (hasImageFile && onViewTap != null) ...[
                GestureDetector(
                  onTap: onViewTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: ZipoColors.focusedOtpFill,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      'View',
                      style: TextStyle(
                        color: ZipoColors.primaryPurple,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              if (uploaded)
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: const BoxDecoration(
                    color: ZipoColors.emerald,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16.sp,
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: ZipoColors.focusedOtpFill,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'Upload',
                    style: TextStyle(
                      color: ZipoColors.primaryPurple,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
