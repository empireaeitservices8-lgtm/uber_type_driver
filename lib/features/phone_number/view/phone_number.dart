import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/phone_number/view_model/phone_number_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class PhoneNumberScreen extends StatefulWidget {
  static const routeName = '/PhoneNumberScreen';

  const PhoneNumberScreen({super.key});

  @override
  State<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  late final PhoneNumberViewModel _viewModel;
  late final FocusNode _phoneFocusNode;

  @override
  void initState() {
    super.initState();
    _viewModel = PhoneNumberViewModel();
    _phoneFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _phoneFocusNode.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _showCountryPicker() {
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
                  'Select country code',
                  style: TextStyle(
                    color: ZipoColors.textDark,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                ...PhoneNumberViewModel.supportedCountryCodes.map(
                  (item) => ListTile(
                    title: Text(
                      item.name,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Text(
                      item.code,
                      style: TextStyle(
                        color: ZipoColors.primaryPurple,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () {
                      _viewModel.setCountryCode(item.code);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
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
            child: Consumer<PhoneNumberViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 12.h),
                                const ZipoBackButton(),
                                SizedBox(height: 30.h),
                                Text(
                                  'Welcome, driver\nEnter your number',
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 27.sp,
                                    fontWeight: FontWeight.w800,
                                    height: 1.22,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  "We'll send a 4-digit code to verify it's you",
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                SizedBox(height: 30.h),
                                Text(
                                  'Mobile number',
                                  style: TextStyle(
                                    color: ZipoColors.textLabel,
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Material(
                                      color: ZipoColors.surfaceInput,
                                      borderRadius: BorderRadius.circular(14.r),
                                      child: InkWell(
                                        onTap: _showCountryPicker,
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        child: Container(
                                          height: 54.h,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                vm.countryCode,
                                                style: TextStyle(
                                                  color: ZipoColors.textDark,
                                                  fontSize: 15.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                color: ZipoColors.textLabel,
                                                size: 18.sp,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: SizedBox(
                                        height: 54.h,
                                        child: TextField(
                                          controller: vm.phoneController,
                                          focusNode: _phoneFocusNode,
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.done,
                                          autofocus: true,
                                          onChanged: vm.onPhoneChanged,
                                          onSubmitted: (_) =>
                                              vm.onContinue(context),
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(
                                                10),
                                            _PhoneSpacingFormatter(),
                                          ],
                                          cursorColor: ZipoColors.primaryPurple,
                                          style: TextStyle(
                                            color: ZipoColors.textDark,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: '98765 43210',
                                            hintStyle: TextStyle(
                                              color: ZipoColors.textMuted
                                                  .withValues(alpha: 0.65),
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            filled: true,
                                            fillColor: ZipoColors.surfaceLight,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 16.h,
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
                                              borderSide: const BorderSide(
                                                color: ZipoColors.borderLight,
                                                width: 1.4,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
                                              borderSide: const BorderSide(
                                                color: ZipoColors.primaryPurple,
                                                width: 1.8,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (vm.errorMessage != null) ...[
                                  SizedBox(height: 8.h),
                                  Text(
                                    vm.errorMessage!,
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                                SizedBox(height: 28.h),
                                ZipoPrimaryButton(
                                  label: 'Continue',
                                  onPressed: () => vm.onContinue(context),
                                ),
                                SizedBox(height: 28.h),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Divider(
                                        color: ZipoColors.borderLight,
                                        thickness: 1,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                      ),
                                      child: Text(
                                        'or',
                                        style: TextStyle(
                                          color: ZipoColors.textMuted,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(
                                        color: ZipoColors.borderLight,
                                        thickness: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 22.h),
                                _SocialAuthButton(
                                  label: 'Continue with Google',
                                  backgroundColor: ZipoColors.surfaceLight,
                                  textColor: ZipoColors.textDark,
                                  borderColor: ZipoColors.borderLight,
                                  badgeColor: const Color(0xFFEA4335),
                                  badgeTextColor: Colors.white,
                                  badgeText: 'G',
                                  onPressed: () =>
                                      vm.onSocialLogin(context, 'Google'),
                                ),
                                SizedBox(height: 12.h),
                                _SocialAuthButton(
                                  label: 'Continue with Apple',
                                  backgroundColor: ZipoColors.appleDark,
                                  textColor: Colors.white,
                                  badgeColor: Colors.white,
                                  badgeTextColor: ZipoColors.appleDark,
                                  badgeText: 'A',
                                  onPressed: () =>
                                      vm.onSocialLogin(context, 'Apple'),
                                ),
                                const Spacer(),
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: 24.h,
                                    bottom: 20.h,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'By continuing you agree to our Driver Terms and Privacy Policy',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ZipoColors.textMuted,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialAuthButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final Color badgeColor;
  final Color badgeTextColor;
  final String badgeText;
  final VoidCallback onPressed;

  const _SocialAuthButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.badgeText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: 1.2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeTextColor,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Formats 10 digits as "98765 43210".
class _PhoneSpacingFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 5) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
