import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/trip/view/trip_sheets.dart';
import 'package:uber_type_driver/features/trip/view_model/trip_view_model.dart';
import 'package:uber_type_driver/helpers/fcm_helper.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

/// Single trip map screen that swaps only its top banner, route overlay, and bottom sheet
/// across: Ride Request -> Navigate to Pickup -> Arrived at Pickup -> Trip in Progress.
class TripScreen extends StatefulWidget {
  static const routeName = '/TripScreen';

  const TripScreen({super.key});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen>
    with SingleTickerProviderStateMixin {
  late final TripViewModel _viewModel;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    FcmHelper.isTripScreenOpen = true;
    _viewModel = TripViewModel();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseScale = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _viewModel.initFromRideData(Map<String, dynamic>.from(args));
      }
      _viewModel.startRequestCountdown(
        onExpired: () {
          if (mounted) Navigator.of(context).pop();
        },
      );
    });
  }

  @override
  void dispose() {
    FcmHelper.isTripScreenOpen = false;
    _pulseController.dispose();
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
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false,
            child: Consumer<TripViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: Container(
                    color: const Color(0xFFEEEBF6),
                    child: Stack(
                      children: [
                        // Clipped map + stage route overlay
                        Positioned.fill(
                          child: ClipRect(
                            child: CustomPaint(
                              painter: _TripMapPainter(stage: vm.stage),
                            ),
                          ),
                        ),

                        // Pulsing driver marker for Arrived at Pickup
                        if (vm.stage == TripStage.arrivedAtPickup)
                          Positioned(
                            top: 112.h,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: AnimatedBuilder(
                                animation: _pulseScale,
                                builder: (context, _) => SizedBox(
                                  width: 84.w,
                                  height: 84.w,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Transform.scale(
                                        scale: _pulseScale.value,
                                        child: Container(
                                          width: 72.w,
                                          height: 72.w,
                                          decoration: BoxDecoration(
                                            color: ZipoColors.primaryPurple
                                                .withValues(alpha: 0.18),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 22.w,
                                        height: 22.w,
                                        decoration: BoxDecoration(
                                          color: ZipoColors.primaryPurple,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Moving purple car marker for Trip in Progress
                        if (vm.stage == TripStage.tripInProgress)
                          Positioned(
                            left: 120.w,
                            top: 186.h,
                            child: AnimatedBuilder(
                              animation: _pulseScale,
                              builder: (context, _) => SizedBox(
                                width: 56.w,
                                height: 56.w,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: _pulseScale.value,
                                      child: Container(
                                        width: 48.w,
                                        height: 48.w,
                                        decoration: BoxDecoration(
                                          color: ZipoColors.primaryPurple
                                              .withValues(alpha: 0.22),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    Transform.rotate(
                                      angle: 0.65,
                                      child: Container(
                                        width: 16.w,
                                        height: 28.h,
                                        decoration: BoxDecoration(
                                          color: ZipoColors.primaryPurple,
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 3.w,
                                          vertical: 6.h,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.55),
                                            borderRadius:
                                                BorderRadius.circular(3.r),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // Top dark banner (changes per stage)
                        Positioned(
                          top: 16.h,
                          left: 20.w,
                          right: 20.w,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: _TopStageBanner(
                              key: ValueKey(vm.stage),
                              vm: vm,
                            ),
                          ),
                        ),

                        // Bottom swappable sheet
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              22.w,
                              12.h,
                              22.w,
                              MediaQuery.of(context).padding.bottom + 18.h,
                            ),
                            decoration: BoxDecoration(
                              color: ZipoColors.surfaceLight,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28.r),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 22,
                                  offset: const Offset(0, -4),
                                ),
                              ],
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 44.w,
                                    height: 4.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDCDCE6),
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                  SizedBox(height: 18.h),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 240),
                                    child: _buildSheetForStage(vm),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetForStage(TripViewModel vm) {
    switch (vm.stage) {
      case TripStage.rideRequest:
        return RideRequestSheet(
          key: const ValueKey('ride-request'),
          vm: vm,
        );
      case TripStage.navigateToPickup:
        return NavigateToPickupSheet(
          key: const ValueKey('nav-pickup'),
          vm: vm,
        );
      case TripStage.arrivedAtPickup:
        return ArrivedAtPickupSheet(
          key: const ValueKey('arrived-pickup'),
          vm: vm,
        );
      case TripStage.tripInProgress:
        return TripInProgressSheet(
          key: const ValueKey('trip-progress'),
          vm: vm,
        );
    }
  }
}

class _TopStageBanner extends StatelessWidget {
  final TripViewModel vm;

  const _TopStageBanner({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    switch (vm.stage) {
      case TripStage.rideRequest:
        final pillParts = [
          if (vm.vehicleCategory.trim().isNotEmpty) vm.vehicleCategory.trim(),
          if (vm.paymentMethod.trim().isNotEmpty) vm.paymentMethod.trim(),
        ];
        final pillLabel =
            pillParts.isEmpty ? 'New Ride Request' : pillParts.join(' · ');
        return _DarkPillContainer(
          child: Center(
            child: Text(
              pillLabel,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      case TripStage.navigateToPickup:
        return _DarkPillContainer(
          borderRadius: 20.r,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(
                Icons.navigation_outlined,
                color: Colors.white,
                size: 22.sp,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.pickupAddress.isNotEmpty
                          ? vm.pickupAddress
                          : 'Navigate to pickup',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (vm.pickupMeta.isNotEmpty || vm.tripDistance != '0 km') ...[
                      SizedBox(height: 2.h),
                      Text(
                        vm.pickupMeta.isNotEmpty
                            ? vm.pickupMeta
                            : '${vm.tripDistance}${vm.durationText.isNotEmpty ? ' · ${vm.durationText}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ZipoColors.mutedLavender,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      case TripStage.arrivedAtPickup:
        return _DarkPillContainer(
          child: Center(
            child: Text(
              'Waiting for ${vm.riderName}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      case TripStage.tripInProgress:
        return _DarkPillContainer(
          borderRadius: 20.r,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(
                Icons.navigation_outlined,
                color: Colors.white,
                size: 22.sp,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Head to ${vm.dropoffAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (vm.tripDistance != '0 km' ||
                        vm.durationText.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        [
                          if (vm.tripDistance != '0 km') vm.tripDistance,
                          if (vm.durationText.isNotEmpty) vm.durationText,
                        ].join(' · '),
                        style: TextStyle(
                          color: ZipoColors.mutedLavender,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _DarkPillContainer extends StatelessWidget {
  final Widget child;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  const _DarkPillContainer({
    required this.child,
    this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: ZipoColors.appleDark,
        borderRadius: BorderRadius.circular(borderRadius ?? 28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TripMapPainter extends CustomPainter {
  final TripStage stage;

  const _TripMapPainter({required this.stage});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.clipRect(Offset.zero & size);

    // Base map land
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFEEEBF6),
    );

    // Soft blue water corner
    canvas.drawCircle(
      Offset(
        stage == TripStage.tripInProgress ? w * 0.16 : w * 0.86,
        h * 0.02,
      ),
      w * 0.28,
      Paint()..color = const Color(0xFFD6E6FF),
    );

    // Mint parks
    final parkPaint = Paint()..color = const Color(0xFFD7F2E7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.05, w * 0.22, h * 0.10),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.24, w * 0.24, h * 0.14),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    if (stage == TripStage.tripInProgress) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.05, h * 0.34, w * 0.24, h * 0.16),
          const Radius.circular(14),
        ),
        parkPaint,
      );
    }

    // White road grid
    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, h * 0.16), Offset(w, h * 0.16), roadPaint);
    canvas.drawLine(Offset(0, h * 0.34), Offset(w, h * 0.34), roadPaint);
    canvas.drawLine(Offset(w * 0.31, 0), Offset(w * 0.31, h), roadPaint);
    canvas.drawLine(Offset(w * 0.68, 0), Offset(w * 0.68, h), roadPaint);

    // Purple route curve per stage
    final routePaint = Paint()
      ..color = ZipoColors.primaryPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    if (stage == TripStage.rideRequest) {
      final path = Path()
        ..moveTo(w * 0.18, h * 0.32)
        ..cubicTo(w * 0.22, h * 0.25, w * 0.42, h * 0.25, w * 0.46, h * 0.20)
        ..quadraticBezierTo(w * 0.56, h * 0.16, w * 0.78, h * 0.11);
      canvas.drawPath(path, routePaint);

      // Start purple circle dot
      canvas.drawCircle(
        Offset(w * 0.18, h * 0.32),
        8,
        Paint()..color = ZipoColors.primaryPurple,
      );
      canvas.drawCircle(
        Offset(w * 0.18, h * 0.32),
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    } else if (stage == TripStage.navigateToPickup) {
      final path = Path()
        ..moveTo(w * 0.18, h * 0.54)
        ..cubicTo(w * 0.20, h * 0.42, w * 0.30, h * 0.34, w * 0.36, h * 0.30)
        ..quadraticBezierTo(w * 0.56, h * 0.24, w * 0.80, h * 0.16);
      canvas.drawPath(path, routePaint);

      // Destination dark square pin
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.80, h * 0.16),
            width: 18,
            height: 18,
          ),
          const Radius.circular(5),
        ),
        Paint()..color = ZipoColors.appleDark,
      );
    } else if (stage == TripStage.tripInProgress) {
      final path = Path()
        ..moveTo(w * 0.18, h * 0.54)
        ..cubicTo(w * 0.18, h * 0.42, w * 0.28, h * 0.34, w * 0.36, h * 0.28)
        ..quadraticBezierTo(w * 0.56, h * 0.22, w * 0.82, h * 0.12);
      canvas.drawPath(path, routePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TripMapPainter oldDelegate) =>
      oldDelegate.stage != stage;
}
