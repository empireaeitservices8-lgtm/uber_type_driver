import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/trip/view_model/cancel_trip_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class CancelTripScreen extends StatefulWidget {
  static const routeName = '/CancelTripScreen';

  const CancelTripScreen({super.key});

  @override
  State<CancelTripScreen> createState() => _CancelTripScreenState();
}

class _CancelTripScreenState extends State<CancelTripScreen> {
  late final CancelTripViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CancelTripViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['rideId'] != null) {
        _viewModel.init(rideId: int.tryParse(args['rideId'].toString()));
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
            child: Consumer<CancelTripViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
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
                                    'Cancel trip?',
                                    style: TextStyle(
                                      color: ZipoColors.textDark,
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 22.h),
                            Text(
                              'Tell us why you want to cancel',
                              style: TextStyle(
                                color: ZipoColors.textMuted,
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ...CancelTripViewModel.cancelReasons.map((reason) {
                              final isSelected = vm.selectedReason == reason;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: GestureDetector(
                                  onTap: () => vm.selectReason(reason),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? ZipoColors.focusedOtpFill
                                          : ZipoColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(14.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? ZipoColors.primaryPurple
                                            : ZipoColors.borderLight,
                                        width: isSelected ? 1.6 : 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            reason,
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 24.w,
                                          height: 24.w,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? ZipoColors.primaryPurple
                                                : Colors.transparent,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? ZipoColors.primaryPurple
                                                  : const Color(0xFFD5D5E2),
                                              width: 1.6,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: isSelected
                                              ? Icon(
                                                  Icons.check_rounded,
                                                  color: Colors.white,
                                                  size: 15.sp,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                            SizedBox(height: 8.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2D6),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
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
                                          'Frequent cancellations lower your score',
                                          style: TextStyle(
                                            color: ZipoColors.textDark,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Cancel only when really needed',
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
                      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
                      child: Column(
                        children: [
                          ZipoPrimaryButton(
                            label: 'Continue trip',
                            onPressed: () => vm.onContinueTrip(context),
                          ),
                          SizedBox(height: 12.h),
                          SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: ElevatedButton(
                              onPressed: () => vm.onConfirmCancel(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFE5E5),
                                foregroundColor: ZipoColors.errorRed,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28.r),
                                ),
                              ),
                              child: Text(
                                'Cancel trip',
                                style: TextStyle(
                                  color: ZipoColors.errorRed,
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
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
