import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/documents_status_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class DocumentsStatusScreen extends StatefulWidget {
  static const routeName = '/DocumentsStatusScreen';

  const DocumentsStatusScreen({super.key});

  @override
  State<DocumentsStatusScreen> createState() => _DocumentsStatusScreenState();
}

class _DocumentsStatusScreenState extends State<DocumentsStatusScreen> {
  late final DocumentsStatusViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DocumentsStatusViewModel()..loadDocuments();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showUploadSheet(String docId, String title) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZipoColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SafeArea(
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
                'Update $title',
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
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _viewModel.updateDocument(context, docId, ImageSource.camera);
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
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _viewModel.updateDocument(
                    context,
                    docId,
                    ImageSource.gallery,
                  );
                },
              ),
            ],
          ),
        ),
      ),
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
            child: Consumer<DocumentsStatusViewModel>(
              builder: (context, vm, _) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      SizedBox(
                        height: 40.w,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: ZipoBackButton(),
                            ),
                            Text(
                              'Documents',
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        'Keep your documents up to date',
                        style: TextStyle(
                          color: ZipoColors.textMuted,
                          fontSize: 13.5.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Expanded(
                        child: ListView.separated(
                          itemCount: vm.documents.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final doc = vm.documents[index];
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
                                onTap: () =>
                                    _showUploadSheet(doc.id, doc.title),
                                borderRadius: BorderRadius.circular(16.r),
                                child: Padding(
                                  padding: EdgeInsets.all(14.w),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42.w,
                                        height: 42.w,
                                        decoration: BoxDecoration(
                                          color: doc.isValid
                                              ? ZipoColors.focusedOtpFill
                                              : const Color(0xFFFFF2D6),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          doc.icon,
                                          color: doc.isValid
                                              ? ZipoColors.primaryPurple
                                              : ZipoColors.driverBadgeAmber,
                                          size: 20.sp,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              doc.title,
                                              style: TextStyle(
                                                color: ZipoColors.textDark,
                                                fontSize: 14.5.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              doc.subtitle,
                                              style: TextStyle(
                                                color: doc.isValid
                                                    ? ZipoColors.textMuted
                                                    : ZipoColors.errorRed,
                                                fontSize: 12.sp,
                                                fontWeight: doc.isValid
                                                    ? FontWeight.w400
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.w,
                                          vertical: 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: doc.isValid
                                              ? ZipoColors.emeraldSoft
                                              : const Color(0xFFFFF2D6),
                                          borderRadius:
                                              BorderRadius.circular(20.r),
                                        ),
                                        child: Text(
                                          doc.isValid ? 'Valid' : 'Update',
                                          style: TextStyle(
                                            color: doc.isValid
                                                ? ZipoColors.emerald
                                                : const Color(0xFFB87400),
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _showUploadSheet('insurance', 'document'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ZipoColors.focusedOtpFill,
                              foregroundColor: ZipoColors.primaryPurple,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            icon: Icon(Icons.upload_rounded, size: 19.sp),
                            label: Text(
                              'Upload new document',
                              style: TextStyle(
                                color: ZipoColors.primaryPurple,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
