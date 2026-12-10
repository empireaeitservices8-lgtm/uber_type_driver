import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/register/view_model/approving_screen_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class ApprovingScreen extends StatefulWidget {
  static const routeName = '/ApprovingScreen';

  const ApprovingScreen({super.key});

  @override
  State<ApprovingScreen> createState() => _ApprovingScreenState();
}

class _ApprovingScreenState extends State<ApprovingScreen>
    with SingleTickerProviderStateMixin {
  late final ApprovingScreenViewModel _viewModel;
  late final AnimationController _badgeController;
  late final Animation<double> _badgeScale;
  late final Animation<double> _contentFade;

  @override
  void initState() {
    super.initState();
    _viewModel = ApprovingScreenViewModel();

    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _badgeScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _badgeController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _badgeController,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
      ),
    );

    _badgeController.forward();
  }

  @override
  void dispose() {
    _badgeController.dispose();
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
            child: Consumer<ApprovingScreenViewModel>(
              builder: (context, vm, _) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      ScaleTransition(
                        scale: _badgeScale,
                        child: Container(
                          width: 112.w,
                          height: 112.w,
                          decoration: const BoxDecoration(
                            color: ZipoColors.emeraldSoft,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 78.w,
                            height: 78.w,
                            decoration: const BoxDecoration(
                              color: ZipoColors.emerald,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 40.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 26.h),
                      FadeTransition(
                        opacity: _contentFade,
                        child: Column(
                          children: [
                            Text(
                              "You're approved!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Welcome to the XLIV GO driver family',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ZipoColors.textMuted,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: 30.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 18.h,
                              ),
                              decoration: BoxDecoration(
                                color: ZipoColors.surfaceCard,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Column(
                                children: List.generate(
                                  vm.statusItems.length,
                                  (index) {
                                    final item = vm.statusItems[index];
                                    final isLast =
                                        index == vm.statusItems.length - 1;
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: isLast ? 0 : 18.h,
                                      ),
                                      child: _StatusRow(item: item),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 15.h,
                              ),
                              decoration: BoxDecoration(
                                color: ZipoColors.focusedOtpFill,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.card_giftcard_rounded,
                                    color: ZipoColors.primaryPurple,
                                    size: 22.sp,
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Sign-up bonus unlocked',
                                          style: TextStyle(
                                            color: ZipoColors.textDark,
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Earn ₹1,000 after your first 20 trips',
                                          style: TextStyle(
                                            color: ZipoColors.textLabel,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      ZipoPrimaryButton(
                        label: 'Go to dashboard',
                        onPressed: () => vm.onGoToDashboard(context),
                      ),
                      SizedBox(height: 28.h),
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

class _StatusRow extends StatelessWidget {
  final ApprovalStatusItem item;

  const _StatusRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: item.isCompleted
                ? ZipoColors.emerald
                : ZipoColors.driverBadgeAmber,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            item.isCompleted
                ? Icons.check_rounded
                : Icons.access_time_rounded,
            color: Colors.white,
            size: 20.sp,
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
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                item.subtitle,
                style: TextStyle(
                  color: ZipoColors.textMuted,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
