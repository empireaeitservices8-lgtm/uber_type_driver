import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/account_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class AccountScreen extends StatefulWidget {
  static const routeName = '/AccountScreen';

  final VoidCallback? onOpenEarningsTab;

  const AccountScreen({super.key, this.onOpenEarningsTab});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AccountViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AccountViewModel()..loadProfile();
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
            child: Consumer<AccountViewModel>(
              builder: (context, vm, _) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 32.h),
                  child: Column(
                    children: [
                      // Profile header
                      Row(
                        children: [
                          Container(
                            width: 60.w,
                            height: 60.w,
                            decoration: const BoxDecoration(
                              color: ZipoColors.primaryPurple,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              vm.driverInitial,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vm.driverName,
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 19.sp,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                GestureDetector(
                                  onTap: () => vm.openRatings(context),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        color: ZipoColors.driverBadgeAmber,
                                        size: 16.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        '${vm.rating} · ${vm.totalTrips}',
                                        style: TextStyle(
                                          color: ZipoColors.textDark,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: ZipoColors.surfaceLight,
                            borderRadius: BorderRadius.circular(20.r),
                            child: InkWell(
                              onTap: () => vm.openEditProfile(context),
                              borderRadius: BorderRadius.circular(20.r),
                              child: SizedBox(
                                width: 46.w,
                                height: 36.h,
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: ZipoColors.primaryPurple,
                                  size: 19.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),

                      // 3 quick action cards
                      Row(
                        children: [
                          Expanded(
                            child: _QuickTile(
                              icon: Icons.description_outlined,
                              label: 'Documents',
                              onTap: () => vm.openDocuments(context),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _QuickTile(
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'Wallet',
                              onTap: () => vm.openWallet(context),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _QuickTile(
                              icon: Icons.bar_chart_rounded,
                              label: 'Earnings',
                              onTap: widget.onOpenEarningsTab ??
                                  () => vm.openEarnings(context),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),

                      // Purple Weekly quest banner
                      Material(
                        color: ZipoColors.primaryPurple,
                        borderRadius: BorderRadius.circular(18.r),
                        child: InkWell(
                          onTap: () => vm.openWeeklyQuest(context),
                          borderRadius: BorderRadius.circular(18.r),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18.r),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  ZipoColors.primaryPurple,
                                  Color(0xFF835CF8),
                                ],
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  color: ZipoColors.driverBadgeAmber,
                                  size: 24.sp,
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Weekly quest',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.5.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        vm.questSummary,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontSize: 12.5.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 22.sp,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Menu list card
                      Container(
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            _AccountMenuRow(
                              icon: Icons.star_outline_rounded,
                              title: 'Ratings',
                              trailingText: vm.rating,
                              onTap: () => vm.openRatings(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.directions_car_outlined,
                              title: 'Vehicle details',
                              onTap: () => vm.openVehicleDetails(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.account_balance_outlined,
                              title: 'Bank details',
                              onTap: () => vm.openBankDetails(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.verified_user_outlined,
                              title: 'Safety toolkit',
                              onTap: () => vm.openSafetyToolkit(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.card_giftcard_outlined,
                              title: 'Refer a driver',
                              onTap: () => vm.openReferADriver(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.help_outline_rounded,
                              title: 'Help',
                              onTap: () => vm.openHelpCenter(context),
                            ),
                            _MenuDivider(),
                            _AccountMenuRow(
                              icon: Icons.settings_outlined,
                              title: 'Settings',
                              onTap: () => vm.openSettings(context),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Log out button
                      TextButton(
                        onPressed: () => vm.logout(context),
                        child: Text(
                          'Log out',
                          style: TextStyle(
                            color: ZipoColors.errorRed,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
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

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZipoColors.surfaceLight,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
          child: Column(
            children: [
              Icon(icon, color: ZipoColors.primaryPurple, size: 22.sp),
              SizedBox(height: 8.h),
              Text(
                label,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _AccountMenuRow({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                color: ZipoColors.focusedOtpFill,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: ZipoColors.primaryPurple,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  color: ZipoColors.driverBadgeAmber,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 6.w),
            ],
            Icon(
              Icons.chevron_right_rounded,
              color: ZipoColors.textMuted,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 70.w, right: 16.w),
      child: const Divider(
        color: ZipoColors.borderLight,
        height: 1,
      ),
    );
  }
}
