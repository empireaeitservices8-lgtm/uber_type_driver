import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/onboarding/view_model/onboarding_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  static const routeName = '/OnboardingScreen';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final OnboardingViewModel _viewModel;
  late final AnimationController _floatController;
  late final Animation<double> _coinFloat;
  late final TapGestureRecognizer _loginRecognizer;

  @override
  void initState() {
    super.initState();
    _viewModel = OnboardingViewModel();
    _loginRecognizer = TapGestureRecognizer()
      ..onTap = () => _viewModel.onLoginTap(context);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _coinFloat = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _loginRecognizer.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: ZipoColors.darkBg,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(
                painter: ZipoDarkBackgroundPainter(showRoad: true),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 18.h),
                      const ZipoBrandHeader(),
                      const Spacer(flex: 2),
                      Center(
                        child: SizedBox(
                          width: 310.w,
                          height: 195.h,
                          child: AnimatedBuilder(
                            animation: _coinFloat,
                            builder: (context, child) {
                              return Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    right: 14.w,
                                    top: 4.h + _coinFloat.value,
                                    child: RupeeCoinBadge(
                                      backgroundColor:
                                          ZipoColors.driverBadgeAmber,
                                      symbolColor: const Color(0xFF6E4300),
                                      size: 48.w,
                                    ),
                                  ),
                                  Positioned(
                                    left: 16.w,
                                    top: 64.h - _coinFloat.value * 0.85,
                                    child: RupeeCoinBadge(
                                      backgroundColor: ZipoColors.coinGreen,
                                      symbolColor: Colors.white,
                                      size: 32.w,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8.h,
                                    child: ZipoCarWidget(width: 245.w),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      Text(
                        'Drive. Earn.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                          letterSpacing: -0.6,
                        ),
                      ),
                      Text(
                        'Repeat.',
                        style: TextStyle(
                          color: ZipoColors.lavenderAccent,
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.6,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Be your own boss. Drive when you want and\nget paid weekly, straight to your bank.',
                        style: TextStyle(
                          color: ZipoColors.mutedLavender,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 36.h),
                      ZipoPrimaryButton(
                        label: 'Start earning',
                        onPressed: () => _viewModel.onStartEarning(context),
                      ),
                      SizedBox(height: 18.h),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: 'Already a driver? ',
                            style: TextStyle(
                              color: ZipoColors.mutedLavender,
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w400,
                            ),
                            children: [
                              TextSpan(
                                text: 'Log in',
                                recognizer: _loginRecognizer,
                                style: TextStyle(
                                  color: ZipoColors.lavenderAccent,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 22.h),
                    ],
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
