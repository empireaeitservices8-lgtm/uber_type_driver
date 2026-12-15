import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/earnings/view_model/earnings_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class EarningsScreen extends StatefulWidget {
  static const routeName = '/EarningsScreen';

  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  late final EarningsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EarningsViewModel()..loadEarnings();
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
          backgroundColor: const Color(0xFFF7F7FB),
          body: SafeArea(
            child: Consumer<EarningsViewModel>(
              builder: (context, vm, _) {
                final summary = vm.summary;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Earnings',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Day / Week / Month segmented control
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(28.r),
                        ),
                        child: Row(
                          children: [
                            _PeriodChip(
                              label: 'Day',
                              isSelected:
                                  vm.selectedPeriod == EarningsPeriod.day,
                              onTap: () => vm.selectPeriod(EarningsPeriod.day),
                            ),
                            _PeriodChip(
                              label: 'Week',
                              isSelected:
                                  vm.selectedPeriod == EarningsPeriod.week,
                              onTap: () => vm.selectPeriod(EarningsPeriod.week),
                            ),
                            _PeriodChip(
                              label: 'Month',
                              isSelected:
                                  vm.selectedPeriod == EarningsPeriod.month,
                              onTap: () =>
                                  vm.selectPeriod(EarningsPeriod.month),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Main chart card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.heading,
                              style: TextStyle(
                                color: ZipoColors.textMuted,
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    summary.totalFormatted,
                                    style: TextStyle(
                                      color: ZipoColors.textDark,
                                      fontSize: 34.sp,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.8,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 7.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ZipoColors.emeraldSoft,
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Text(
                                    summary.trendBadge,
                                    style: TextStyle(
                                      color: ZipoColors.emerald,
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 22.h),

                            // Interactive vertical bar chart
                            SizedBox(
                              height: 158.h,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(summary.bars.length,
                                    (index) {
                                  final bar = summary.bars[index];
                                  final isSelected =
                                      vm.selectedBarIndex == index;
                                  final barHeight =
                                      (94.h * bar.normalizedHeight)
                                          .clamp(28.h, 96.h);
                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () => vm.selectBar(index),
                                      behavior: HitTestBehavior.opaque,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          if (isSelected)
                                            Container(
                                              margin:
                                                  EdgeInsets.only(bottom: 6.h),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8.w,
                                                vertical: 4.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: ZipoColors.appleDark,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                              ),
                                              child: Text(
                                                vm.formatAmount(bar.amount),
                                                maxLines: 1,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            )
                                          else
                                            SizedBox(height: 26.h),
                                          AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 220),
                                            width: 28.w,
                                            height: barHeight,
                                            decoration: BoxDecoration(
                                              gradient: isSelected
                                                  ? const LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                      colors: [
                                                        ZipoColors
                                                            .primaryPurple,
                                                        ZipoColors
                                                            .primaryPurpleDark,
                                                      ],
                                                    )
                                                  : null,
                                              color: isSelected
                                                  ? null
                                                  : const Color(0xFFEBE8FB),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                          ),
                                          SizedBox(height: 10.h),
                                          Text(
                                            bar.label,
                                            style: TextStyle(
                                              color: isSelected
                                                  ? ZipoColors.primaryPurple
                                                  : ZipoColors.textMuted,
                                              fontSize: 11.5.sp,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22.h),

                      // 3 summary metrics
                      Row(
                        children: [
                          Expanded(
                            child: _MetricColumn(
                              value: '${summary.trips}',
                              label: 'Trips',
                            ),
                          ),
                          Expanded(
                            child: _MetricColumn(
                              value: summary.onlineHours,
                              label: 'Online',
                            ),
                          ),
                          Expanded(
                            child: _MetricColumn(
                              value: summary.tips,
                              label: 'Tips',
                              valueColor: ZipoColors.emerald,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 22.h),

                      // Navigation action rows
                      Container(
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            _EarningsNavRow(
                              icon: Icons.bar_chart_rounded,
                              iconBg: ZipoColors.focusedOtpFill,
                              iconColor: ZipoColors.primaryPurple,
                              title: 'Trip earnings',
                              subtitle: summary.tripsSubtitle,
                              onTap: () => vm.openTripHistory(context),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: const Divider(
                                color: ZipoColors.borderLight,
                                height: 1,
                              ),
                            ),
                            _EarningsNavRow(
                              icon: Icons.account_balance_wallet_outlined,
                              iconBg: ZipoColors.focusedOtpFill,
                              iconColor: ZipoColors.primaryPurple,
                              title: 'Cash vs online',
                              subtitle: summary.cashVsOnline,
                              onTap: () => vm.openWalletPayouts(context),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: const Divider(
                                color: ZipoColors.borderLight,
                                height: 1,
                              ),
                            ),
                            _EarningsNavRow(
                              icon: Icons.bolt_rounded,
                              iconBg: const Color(0xFFFFF2D6),
                              iconColor: ZipoColors.driverBadgeAmber,
                              title: 'Incentives & quests',
                              subtitle: '14 of 20 trips · ₹1,500 bonus',
                              onTap: () => vm.openIncentives(context),
                            ),
                          ],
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

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 38.h,
          decoration: BoxDecoration(
            color:
                isSelected ? ZipoColors.primaryPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(24.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : ZipoColors.textLabel,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const _MetricColumn({
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? ZipoColors.textDark,
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          label,
          style: TextStyle(
            color: ZipoColors.textMuted,
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _EarningsNavRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _EarningsNavRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 20.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: ZipoColors.textMuted,
                      fontSize: 12.5.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: ZipoColors.textMuted,
              size: 22.sp,
            ),
          ],
        ),
      ),
    );
  }
}
