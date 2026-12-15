import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/register/view_model/personal_details_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class PersonalDetailsScreen extends StatefulWidget {
  static const routeName = '/PersonalDetailsScreen';

  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  late final PersonalDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PersonalDetailsViewModel();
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
                  'Profile photo',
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
                    _viewModel.pickProfileImage(ImageSource.camera);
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
                    _viewModel.pickProfileImage(ImageSource.gallery);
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
            child: Consumer<PersonalDetailsViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ZipoStepHeader(
                                title: 'Personal details',
                                currentStep: 1,
                                totalSteps: 4,
                              ),
                              SizedBox(height: 26.h),
                              Center(
                                child: GestureDetector(
                                  onTap: _showPhotoPickerSheet,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 86.w,
                                        height: 86.w,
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
                              SizedBox(height: 24.h),
                              _RegisterInputField(
                                label: 'Full name',
                                hint: 'Daniel Kurian',
                                icon: Icons.person_outline_rounded,
                                controller: vm.fullNameController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              _RegisterInputField(
                                label: 'Email',
                                hint: 'daniel.k@email.com',
                                icon: Icons.mail_outline_rounded,
                                controller: vm.emailController,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              _RegisterInputField(
                                label: 'City',
                                hint: 'Kozhikode, Kerala',
                                icon: Icons.location_on_outlined,
                                controller: vm.cityController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              _RegisterInputField(
                                label: 'Referral code (optional)',
                                hint: 'Enter code',
                                icon: Icons.card_giftcard_outlined,
                                controller: vm.referralCodeController,
                                textCapitalization:
                                    TextCapitalization.characters,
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
                        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
                        child: ZipoPrimaryButton(
                          label: 'Continue',
                          isLoading: vm.isSubmitting,
                          onPressed: () => vm.onContinue(context),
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

class _RegisterInputField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;

  const _RegisterInputField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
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
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          onChanged: onChanged,
          cursorColor: ZipoColors.primaryPurple,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: ZipoColors.textMuted.withValues(alpha: 0.75),
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Icon(
              icon,
              color: ZipoColors.textLabel.withValues(alpha: 0.75),
              size: 20.sp,
            ),
            filled: true,
            fillColor: ZipoColors.surfaceLight,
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
              borderSide: const BorderSide(
                color: ZipoColors.primaryPurple,
                width: 1.8,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
