import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/earnings/view_model/wallet_payouts_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class WalletPayoutsScreen extends StatefulWidget {
  static const routeName = '/WalletPayoutsScreen';

  const WalletPayoutsScreen({super.key});

  @override
  State<WalletPayoutsScreen> createState() => _WalletPayoutsScreenState();
}

class _WalletPayoutsScreenState extends State<WalletPayoutsScreen> {
  late final WalletPayoutsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WalletPayoutsViewModel()..loadWallet();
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
            child: Consumer<WalletPayoutsViewModel>(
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
                              'Wallet',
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

                      // Purple balance card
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
                                  width: 155.w,
                                  height: 155.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(22.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Available balance',
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      vm.formattedBalance,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 34.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                    SizedBox(height: 20.h),
                                    Row(
                                      children: [
                                        ElevatedButton(
                                          onPressed: () => vm.cashOut(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor:
                                                ZipoColors.primaryPurple,
                                            elevation: 0,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 24.w,
                                              vertical: 11.h,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24.r),
                                            ),
                                          ),
                                          child: Text(
                                            'Cash out',
                                            style: TextStyle(
                                              color: ZipoColors.primaryPurple,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 14.w),
                                        Expanded(
                                          child: Text(
                                            vm.autoPayoutLabel,
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.82),
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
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

                      // Bank account section
                      Text(
                        'Bank account',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42.w,
                              height: 42.w,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.account_balance_outlined,
                                color: ZipoColors.primaryPurple,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vm.bankTitle,
                                    style: TextStyle(
                                      color: ZipoColors.textDark,
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    vm.bankHolder,
                                    style: TextStyle(
                                      color: ZipoColors.textMuted,
                                      fontSize: 12.5.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: ZipoColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'Primary',
                                style: TextStyle(
                                  color: ZipoColors.emerald,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 26.h),

                      // Recent payouts section
                      Text(
                        'Recent payouts',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      if (vm.isFetching)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (vm.payouts.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Text(
                            vm.errorMessage ?? 'No payouts yet',
                            style: TextStyle(
                              color: ZipoColors.textMuted,
                              fontSize: 13.5.sp,
                            ),
                          ),
                        )
                      else
                        ...vm.payouts.map(
                        (payout) => Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: Row(
                            children: [
                              Container(
                                width: 42.w,
                                height: 42.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.emeraldSoft,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: ZipoColors.emerald,
                                  size: 19.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      payout.title,
                                      style: TextStyle(
                                        color: ZipoColors.textDark,
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      payout.date,
                                      style: TextStyle(
                                        color: ZipoColors.textMuted,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                payout.amount,
                                style: TextStyle(
                                  color: ZipoColors.emerald,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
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
