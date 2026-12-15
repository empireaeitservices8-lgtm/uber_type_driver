import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/edit_profile_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  static const routeName = '/EditProfileScreen';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final EditProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EditProfileViewModel()..loadProfile();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showPhotoPickerSheet() {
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
                'Update profile photo',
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
                  _viewModel.pickImage(ImageSource.camera);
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
                  _viewModel.pickImage(ImageSource.gallery);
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
            child: Consumer<EditProfileViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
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
                                      'Edit profile',
                                      style: TextStyle(
                                        color: ZipoColors.textDark,
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 26.h),
                              Center(
                                child: GestureDetector(
                                  onTap: _showPhotoPickerSheet,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 88.w,
                                        height: 88.w,
                                        decoration: BoxDecoration(
                                          color: ZipoColors.primaryPurple,
                                          shape: BoxShape.circle,
                                          image: vm.profileImage != null
                                              ? DecorationImage(
                                                  image: FileImage(
                                                    vm.profileImage!,
                                                  ),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        alignment: Alignment.center,
                                        child: vm.profileImage == null
                                            ? Text(
                                                vm.avatarInitial,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 34.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              )
                                            : null,
                                      ),
                                      Positioned(
                                        right: -2.w,
                                        bottom: 0,
                                        child: Container(
                                          width: 30.w,
                                          height: 30.w,
                                          decoration: BoxDecoration(
                                            color: ZipoColors.primaryPurpleDark,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2.2,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.camera_alt_outlined,
                                            color: Colors.white,
                                            size: 15.sp,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 26.h),
                              _EditProfileField(
                                label: 'Full name',
                                icon: Icons.person_outline_rounded,
                                controller: vm.fullNameController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              _EditProfileField(
                                label: 'Mobile number',
                                icon: Icons.call_outlined,
                                controller: vm.phoneController,
                                keyboardType: TextInputType.phone,
                                readOnly: true,
                                trailingBadge: 'Verified',
                              ),
                              SizedBox(height: 16.h),
                              _EditProfileField(
                                label: 'Email',
                                icon: Icons.mail_outline_rounded,
                                controller: vm.emailController,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              _EditProfileField(
                                label: 'City',
                                icon: Icons.location_on_outlined,
                                controller: vm.cityController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                onChanged: vm.onFieldChanged,
                              ),
                              if (vm.errorMessage != null) ...[
                                SizedBox(height: 12.h),
                                Text(
                                  vm.errorMessage!,
                                  style: TextStyle(
                                    color: ZipoColors.errorRed,
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              SizedBox(height: 24.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                        child: ZipoPrimaryButton(
                          label: 'Save changes',
                          isLoading: vm.isSaving,
                          onPressed: () => vm.saveProfile(context),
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

class _EditProfileField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final bool readOnly;
  final String? trailingBadge;
  final ValueChanged<String>? onChanged;

  const _EditProfileField({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.readOnly = false,
    this.trailingBadge,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: ZipoColors.textLabel,
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          onChanged: onChanged,
          cursorColor: ZipoColors.primaryPurple,
          style: TextStyle(
            color: readOnly ? ZipoColors.textMuted : ZipoColors.textDark,
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: ZipoColors.textLabel.withValues(alpha: 0.75),
              size: 20.sp,
            ),
            suffixIcon: trailingBadge != null
                ? Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: ZipoColors.emeraldSoft,
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            trailingBadge!,
                            style: TextStyle(
                              color: ZipoColors.emerald,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            filled: true,
            fillColor:
                readOnly ? ZipoColors.surfaceCard : ZipoColors.surfaceLight,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 15.h,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
              borderSide: const BorderSide(
                color: ZipoColors.borderLight,
                width: 1.3,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
              borderSide: BorderSide(
                color: readOnly
                    ? ZipoColors.borderLight
                    : ZipoColors.primaryPurple,
                width: readOnly ? 1.3 : 1.8,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
