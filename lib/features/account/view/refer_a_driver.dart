import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/refer_a_driver_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class ReferADriverScreen extends StatefulWidget {
  static const routeName = '/ReferADriverScreen';

  const ReferADriverScreen({super.key});

  @override
  State<ReferADriverScreen> createState() => _ReferADriverScreenState();
}

class _ReferADriverScreenState extends State<ReferADriverScreen> {
  late final ReferADriverViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ReferADriverViewModel()..loadReferral();
  }

  @override
  void dispose() {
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
            child: Consumer<ReferADriverViewModel>(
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
                              'Refer a driver',
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Purple hero card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22.r),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                ZipoColors.primaryPurple,
                                Color(0xFF835CF8),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -30.w,
                                top: -25.h,
                                child: Container(
                                  width: 150.w,
                                  height: 150.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 24.w,
                                  vertical: 28.h,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.card_giftcard_rounded,
                                      color: Colors.white,
                                      size: 44.sp,
                                    ),
                                    SizedBox(height: 14.h),
                                    Text(
                                      'Refer & earn ₹1,000',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'Earn ₹1,000 when your friend completes\ntheir first 20 trips.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13.sp,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Referral code copy box
                      Container(
                        padding: EdgeInsets.fromLTRB(18.w, 10.h, 10.w, 10.h),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                vm.referralCode,
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => vm.copyCode(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ZipoColors.primaryPurple,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 10.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22.r),
                                ),
                              ),
                              child: Text(
                                'Copy',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 26.h),

                      // How it works
                      Text(
                        'How it works',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ...List.generate(vm.howItWorksSteps.length, (index) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: Row(
                            children: [
                              Container(
                                width: 30.w,
                                height: 30.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.focusedOtpFill,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: ZipoColors.primaryPurple,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Text(
                                  vm.howItWorksSteps[index],
                                  style: TextStyle(
                                    color: ZipoColors.textLabel,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.only(bottom: 24.h),
                        child: SizedBox(
                          width: double.infinity,
                          height: 54.h,
                          child: ElevatedButton.icon(
                            onPressed: () => vm.shareReferralLink(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ZipoColors.primaryPurple,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            icon: Icon(Icons.ios_share_rounded, size: 19.sp),
                            label: Text(
                              'Share referral link',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5.sp,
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
