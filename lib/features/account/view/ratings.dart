import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/ratings_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class RatingsScreen extends StatefulWidget {
  static const routeName = '/RatingsScreen';

  const RatingsScreen({super.key});

  @override
  State<RatingsScreen> createState() => _RatingsScreenState();
}

class _RatingsScreenState extends State<RatingsScreen> {
  late final RatingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RatingsViewModel()..loadRatings();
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
            child: Consumer<RatingsViewModel>(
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
                              'Ratings',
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

                      // Overall rating summary card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 22.h,
                        ),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceCard,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  vm.overallRating,
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 40.sp,
                                    fontWeight: FontWeight.w800,
                                    height: 1.05,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    5,
                                    (_) => Icon(
                                      Icons.star_rounded,
                                      color: ZipoColors.driverBadgeAmber,
                                      size: 16.sp,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  vm.tripsLabel,
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 24.w),
                            Expanded(
                              child: Column(
                                children: vm.breakdown.map((row) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 8.h),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 14.w,
                                          child: Text(
                                            '${row.stars}',
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6.r),
                                            child: LinearProgressIndicator(
                                              value: row.ratio,
                                              minHeight: 7.h,
                                              backgroundColor:
                                                  const Color(0xFFE7E6F2),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                      Color>(
                                                ZipoColors.driverBadgeAmber,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Compliments section
                      Text(
                        'Compliments',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: vm.compliments.map((compliment) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 10.h,
                            ),
                            decoration: BoxDecoration(
                              color: ZipoColors.focusedOtpFill,
                              borderRadius: BorderRadius.circular(22.r),
                            ),
                            child: Text(
                              compliment,
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 26.h),

                      // Recent feedback section
                      Text(
                        'Recent feedback',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ...vm.recentFeedback.map(
                        (feedback) => Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: ZipoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: ZipoColors.borderLight,
                              width: 1.15,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42.w,
                                height: 42.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.primaryPurple,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  feedback.initial,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            feedback.riderName,
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: List.generate(
                                            feedback.stars,
                                            (_) => Icon(
                                              Icons.star_rounded,
                                              color:
                                                  ZipoColors.driverBadgeAmber,
                                              size: 14.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      feedback.comment,
                                      style: TextStyle(
                                        color: ZipoColors.textMuted,
                                        fontSize: 12.5.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
