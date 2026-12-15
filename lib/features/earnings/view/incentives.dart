import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/earnings/view_model/incentives_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class IncentivesScreen extends StatefulWidget {
  static const routeName = '/IncentivesScreen';

  const IncentivesScreen({super.key});

  @override
  State<IncentivesScreen> createState() => _IncentivesScreenState();
}

class _IncentivesScreenState extends State<IncentivesScreen> {
  late final IncentivesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = IncentivesViewModel()..loadIncentives();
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
            child: Consumer<IncentivesViewModel>(
              builder: (context, vm, _) {
                return SingleChildScrollView(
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
                              'Incentives',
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

                      // Purple Weekly Quest card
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
                                Color(0xFF845EF8),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -30.w,
                                top: -25.h,
                                child: Container(
                                  width: 155.w,
                                  height: 155.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(20.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                      child: Text(
                                        vm.questTag,
                                        style: TextStyle(
                                          color: ZipoColors.primaryPurple,
                                          fontSize: 10.5.sp,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 14.h),
                                    Text(
                                      vm.questTitle,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      vm.questSubtitle,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13.5.sp,
                                      ),
                                    ),
                                    SizedBox(height: 20.h),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: LinearProgressIndicator(
                                        value: vm.questProgress,
                                        minHeight: 8.h,
                                        backgroundColor:
                                            Colors.white.withValues(alpha: 0.25),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${vm.completedTrips} of ${vm.targetTrips} trips',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          vm.endsInLabel,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.82),
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 26.h),

                      // Peak hours section
                      Text(
                        'Peak hours',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ...vm.peakBonuses.map(
                        (bonus) => Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 15.h,
                            ),
                            decoration: BoxDecoration(
                              color: bonus.cardColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: bonus.iconBgColor,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    bonus.icon,
                                    color: bonus.accentColor,
                                    size: 19.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        bonus.title,
                                        style: TextStyle(
                                          color: ZipoColors.textDark,
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        bonus.subtitle,
                                        style: TextStyle(
                                          color: ZipoColors.textMuted,
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  bonus.reward,
                                  style: TextStyle(
                                    color: bonus.accentColor,
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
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
