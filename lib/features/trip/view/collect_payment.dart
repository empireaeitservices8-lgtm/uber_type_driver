import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/trip/view_model/collect_payment_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class CollectPaymentScreen extends StatefulWidget {
  static const routeName = '/CollectPaymentScreen';

  const CollectPaymentScreen({super.key});

  @override
  State<CollectPaymentScreen> createState() => _CollectPaymentScreenState();
}

class _CollectPaymentScreenState extends State<CollectPaymentScreen> {
  late final CollectPaymentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CollectPaymentViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _viewModel.initFromCompletedData(Map<String, dynamic>.from(args));
      }
    });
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
            child: Consumer<CollectPaymentViewModel>(
              builder: (context, vm, _) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              SizedBox(height: 36.h),
                              Container(
                                width: 78.w,
                                height: 78.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.emeraldSoft,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 54.w,
                                  height: 54.w,
                                  decoration: const BoxDecoration(
                                    color: ZipoColors.emerald,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 30.sp,
                                  ),
                                ),
                              ),
                              SizedBox(height: 18.h),
                              Text(
                                'Trip completed',
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                vm.routeSummary,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 13.sp,
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Text(
                                vm.totalCollectAmount,
                                style: TextStyle(
                                  color: ZipoColors.primaryPurple,
                                  fontSize: 40.sp,
                                  fontWeight: FontWeight.w800,
                                  height: 1.05,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                vm.isCashPayment
                                    ? 'Collect from rider'
                                    : (vm.completionMessage.isNotEmpty
                                        ? vm.completionMessage
                                        : 'Total trip fare'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 12.5.sp,
                                ),
                              ),
                              SizedBox(height: 24.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18.w,
                                  vertical: 16.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ZipoColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: Column(
                                  children: [
                                    _FareRow(
                                      label: 'Trip fare',
                                      value: vm.tripFare,
                                    ),
                                    SizedBox(height: 12.h),
                                    _FareRow(
                                      label: 'Booking fee',
                                      value: vm.bookingFee,
                                    ),
                                    SizedBox(height: 12.h),
                                    _FareRow(
                                      label: 'Taxes & GST',
                                      value: vm.taxesAndGst,
                                    ),
                                    SizedBox(height: 12.h),
                                    _FareRow(
                                      label: 'XLIV GO commission',
                                      value: vm.commission,
                                    ),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 14.h),
                                      child: const Divider(
                                        color: ZipoColors.borderLight,
                                        height: 1,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Your earnings',
                                          style: TextStyle(
                                            color: ZipoColors.textDark,
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          vm.yourEarnings,
                                          style: TextStyle(
                                            color: ZipoColors.primaryPurple,
                                            fontSize: 15.5.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF2D6),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: const Color(0xFFC2820A),
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            vm.paymentMethod,
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            vm.isCashPayment
                                                ? 'Collect ${vm.totalCollectAmount} from ${vm.riderFirstName}'
                                                : (vm.completionMessage
                                                        .isNotEmpty
                                                    ? vm.completionMessage
                                                    : 'Paid via ${vm.paymentMethod}'),
                                            style: TextStyle(
                                              color: ZipoColors.textLabel,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                        child: ZipoPrimaryButton(
                          label: vm.isCashPayment
                              ? 'Collect ${vm.totalCollectAmount} cash'
                              : 'Continue',
                          onPressed: () => vm.onCollectCash(context),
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

class _FareRow extends StatelessWidget {
  final String label;
  final String value;

  const _FareRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: ZipoColors.textMuted,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
