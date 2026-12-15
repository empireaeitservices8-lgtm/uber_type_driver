import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/otp_verify/view_model/otp_verify_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class OtpVerifyParams {
  final String countryCode;
  final String phoneNumber;
  final String rawPhoneNumber;

  const OtpVerifyParams({
    this.countryCode = '+91',
    this.phoneNumber = '',
    this.rawPhoneNumber = '',
  });
}

class OtpVerifyScreen extends StatefulWidget {
  static const routeName = '/OtpVerifyScreen';

  final OtpVerifyParams params;

  const OtpVerifyScreen({
    super.key,
    this.params = const OtpVerifyParams(),
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen>
    with SingleTickerProviderStateMixin {
  late final OtpVerifyViewModel _viewModel;
  late final AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _viewModel = OtpVerifyViewModel()
      ..init(
        phoneNumber: widget.params.rawPhoneNumber.isNotEmpty
            ? widget.params.rawPhoneNumber
            : widget.params.phoneNumber,
      );
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorController.dispose();
    _viewModel.dispose();
    super.dispose();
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
            bottom: false,
            child: Consumer<OtpVerifyViewModel>(
              builder: (context, vm, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 12.h),
                          const ZipoBackButton(),
                          SizedBox(height: 30.h),
                          Text(
                            'Verify your number',
                            style: TextStyle(
                              color: ZipoColors.textDark,
                              fontSize: 27.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Enter the code sent to ${widget.params.countryCode} ${widget.params.phoneNumber}',
                            style: TextStyle(
                              color: ZipoColors.textMuted,
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              OtpVerifyViewModel.otpLength,
                              (index) => _OtpDigitBox(
                                digit: vm.digits[index],
                                isActive: vm.activeIndex == index,
                                cursorAnimation: _cursorController,
                                onTap: () => vm.selectSlot(index),
                              ),
                            ),
                          ),
                          if (vm.errorMessage != null) ...[
                            SizedBox(height: 10.h),
                            Text(
                              vm.errorMessage!,
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          SizedBox(height: 20.h),
                          vm.canResend
                              ? GestureDetector(
                                  onTap: () => vm.resendCode(context),
                                  child: Text(
                                    'Resend code',
                                    style: TextStyle(
                                      color: ZipoColors.primaryPurple,
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : Text(
                                  'Resend code in ${vm.formattedTimer}',
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                          SizedBox(height: 22.h),
                          ZipoPrimaryButton(
                            label: 'Verify',
                            isLoading: vm.isVerifying,
                            onPressed: () => vm.verifyOtp(context),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: ZipoColors.surfaceKeypad,
                        padding: EdgeInsets.only(
                          top: 14.h,
                          bottom: MediaQuery.of(context).padding.bottom + 14.h,
                          left: 20.w,
                          right: 20.w,
                        ),
                        child: _OtpNumericKeypad(
                          onDigitPressed: (digit) {
                            HapticFeedback.selectionClick();
                            vm.appendDigit(digit);
                          },
                          onBackspacePressed: () {
                            HapticFeedback.selectionClick();
                            vm.deleteDigit();
                          },
                        ),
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

class _OtpDigitBox extends StatelessWidget {
  final String digit;
  final bool isActive;
  final Animation<double> cursorAnimation;
  final VoidCallback onTap;

  const _OtpDigitBox({
    required this.digit,
    required this.isActive,
    required this.cursorAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 72.w,
        height: 68.h,
        decoration: BoxDecoration(
          color:
              isActive ? ZipoColors.focusedOtpFill : ZipoColors.surfaceInput,
          borderRadius: BorderRadius.circular(16.r),
          border: isActive
              ? Border.all(
                  color: ZipoColors.primaryPurple,
                  width: 1.8,
                )
              : Border.all(color: Colors.transparent, width: 1.8),
        ),
        alignment: Alignment.center,
        child: digit.isNotEmpty
            ? Text(
                digit,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                ),
              )
            : isActive
                ? FadeTransition(
                    opacity: cursorAnimation,
                    child: Container(
                      width: 2.w,
                      height: 24.h,
                      decoration: BoxDecoration(
                        color: ZipoColors.primaryPurple,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
      ),
    );
  }
}

class _OtpNumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;

  const _OtpNumericKeypad({
    required this.onDigitPressed,
    required this.onBackspacePressed,
  });

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'back'],
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: rows.map((row) {
        return Expanded(
          child: Row(
            children: row.map((key) {
              if (key.isEmpty) {
                return const Expanded(child: SizedBox.shrink());
              }
              if (key == 'back') {
                return Expanded(
                  child: _KeypadButton(
                    onTap: onBackspacePressed,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: ZipoColors.textDark,
                      size: 28.sp,
                    ),
                  ),
                );
              }
              return Expanded(
                child: _KeypadButton(
                  onTap: () => onDigitPressed(key),
                  child: Text(
                    key,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 23.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _KeypadButton({
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        splashColor: ZipoColors.primaryPurple.withValues(alpha: 0.12),
        highlightColor: ZipoColors.primaryPurple.withValues(alpha: 0.06),
        child: Center(child: child),
      ),
    );
  }
}
