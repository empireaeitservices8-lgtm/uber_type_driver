import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/home/view_model/home_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/HomeScreen';

  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenAccount;

  const HomeScreen({
    super.key,
    this.onOpenNotifications,
    this.onOpenAccount,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final HomeViewModel _viewModel;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.92, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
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
        child: Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            return SafeArea(
              bottom: false,
              child: Container(
                color: const Color(0xFFEEEBF6),
                child: Stack(
                  children: [
                    // Stylized map canvas
                    Positioned.fill(
                      child: ClipRect(
                        child: CustomPaint(
                          painter: _DriverMapPainter(isOnline: vm.isOnline),
                        ),
                      ),
                    ),

                    // Nearby car markers
                    if (!vm.isOnline) ...[
                      Positioned(
                        left: 72.w,
                        top: 112.h,
                        child: const _TopDownCarMarker(angle: 0.55),
                      ),
                      Positioned(
                        right: 68.w,
                        top: 148.h,
                        child: const _TopDownCarMarker(angle: -0.45),
                      ),
                      Positioned(
                        left: 108.w,
                        top: 326.h,
                        child: const _TopDownCarMarker(angle: 1.15),
                      ),
                    ] else ...[
                      Positioned(
                        right: 64.w,
                        top: 148.h,
                        child: const _TopDownCarMarker(angle: -0.45),
                      ),
                      Positioned(
                        left: 66.w,
                        top: 288.h,
                        child: const _TopDownCarMarker(angle: 0.45),
                      ),
                    ],

                    // Animated driver location marker
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeInOutCubic,
                      left: vm.isOnline ? 168.w : 148.w,
                      top: vm.isOnline ? 248.h : 196.h,
                    child: AnimatedBuilder(
                      animation: _pulseScale,
                      builder: (context, child) {
                        final markerColor = vm.isOnline
                            ? ZipoColors.emerald
                            : ZipoColors.primaryPurple;
                        return SizedBox(
                          width: 96.w,
                          height: 96.w,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: _pulseScale.value,
                                child: Container(
                                  width: 84.w,
                                  height: 84.w,
                                  decoration: BoxDecoration(
                                    color: markerColor.withValues(alpha: 0.16),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Container(
                                width: 46.w,
                                height: 46.w,
                                decoration: BoxDecoration(
                                  color: markerColor.withValues(alpha: 0.24),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                width: 22.w,
                                height: 22.w,
                                decoration: BoxDecoration(
                                  color: markerColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          markerColor.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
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

                  // Top floating controls + online surge banner
                  Positioned(
                    top: 12.h,
                    left: 18.w,
                    right: 18.w,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              _FloatingSquareButton(
                                icon: Icons.menu_rounded,
                                onTap: widget.onOpenAccount ?? () {},
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _TopStatusPill(
                                  isOnline: vm.isOnline,
                                  earnings: vm.todayEarnings,
                                  onTap: () => vm.toggleOnlineStatus(context),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              _FloatingSquareButton(
                                icon: Icons.notifications_none_rounded,
                                showBadge:
                                    !vm.isOnline && vm.hasUnreadNotifications,
                                onTap: () {
                                  vm.markNotificationsRead();
                                  widget.onOpenNotifications?.call();
                                },
                              ),
                            ],
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, -0.2),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                            child: vm.isOnline
                                ? Padding(
                                    key: const ValueKey('demand-banner'),
                                    padding: EdgeInsets.only(top: 14.h),
                                    child: GestureDetector(
                                      onTap: () =>
                                          vm.openIncomingRide(context),
                                      child: Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.w,
                                          vertical: 12.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF1D6),
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.06),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.bolt_rounded,
                                              color:
                                                  ZipoColors.driverBadgeAmber,
                                              size: 20.sp,
                                            ),
                                            SizedBox(width: 8.w),
                                            Expanded(
                                              child: Text(
                                                vm.demandAlert,
                                                style: TextStyle(
                                                  color: ZipoColors.textDark,
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey('no-banner'),
                                  ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom driver status sheet
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 18.h),
                      decoration: BoxDecoration(
                        color: ZipoColors.surfaceLight,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28.r),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.07),
                            blurRadius: 20,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 44.w,
                              height: 4.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCDCE6),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            layoutBuilder: (currentChild, previousChildren) =>
                                Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            ),
                            child: Column(
                              key: ValueKey(vm.isOnline),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        vm.isOnline
                                            ? 'Looking for rides...'
                                            : "You're offline",
                                        style: TextStyle(
                                          color: ZipoColors.textDark,
                                          fontSize: 22.sp,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    ),
                                    if (vm.isOnline &&
                                        vm.dummyRideSecondsLeft > 0)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 5.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ZipoColors.focusedOtpFill,
                                          borderRadius:
                                              BorderRadius.circular(20.r),
                                        ),
                                        child: Text(
                                          'Ride in ${vm.dummyRideSecondsLeft}s',
                                          style: TextStyle(
                                            color: ZipoColors.primaryPurple,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  vm.isOnline
                                      ? 'Stay in busy areas to get requests faster'
                                      : 'Go online to start receiving ride requests',
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  value: '${vm.tripsToday}',
                                  label: 'Trips today',
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _StatTile(
                                  value: vm.onlineHours,
                                  label: 'Online',
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _StatTile(
                                  value: vm.isOnline
                                      ? vm.todayEarnings
                                      : vm.rating.toStringAsFixed(2),
                                  label: vm.isOnline ? 'Earned' : 'Rating',
                                  valueColor: vm.isOnline
                                      ? ZipoColors.primaryPurple
                                      : ZipoColors.driverBadgeAmber,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          if (!vm.isOnline)
                            SizedBox(
                              width: double.infinity,
                              height: 54.h,
                              child: ElevatedButton.icon(
                                onPressed: () => vm.goOnline(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ZipoColors.primaryPurple,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28.r),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.power_settings_new_rounded,
                                  size: 20.sp,
                                ),
                                label: Text(
                                  'Go online',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              height: 54.h,
                              child: OutlinedButton.icon(
                                onPressed: vm.goOffline,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: ZipoColors.surfaceLight,
                                  foregroundColor: ZipoColors.textDark,
                                  side: const BorderSide(
                                    color: ZipoColors.borderLight,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28.r),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.power_settings_new_rounded,
                                  size: 20.sp,
                                  color: ZipoColors.textDark,
                                ),
                                label: Text(
                                  'Go offline',
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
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
    );
  }
}

class _FloatingSquareButton extends StatelessWidget {
  final IconData icon;
  final bool showBadge;
  final VoidCallback onTap;

  const _FloatingSquareButton({
    required this.icon,
    this.showBadge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZipoColors.surfaceLight,
      borderRadius: BorderRadius.circular(14.r),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: SizedBox(
          width: 44.w,
          height: 44.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: ZipoColors.textDark, size: 22.sp),
              if (showBadge)
                Positioned(
                  right: 10.w,
                  top: 10.w,
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: ZipoColors.errorRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopStatusPill extends StatelessWidget {
  final bool isOnline;
  final String earnings;
  final VoidCallback onTap;

  const _TopStatusPill({
    required this.isOnline,
    required this.earnings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZipoColors.surfaceLight,
      borderRadius: BorderRadius.circular(26.r),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26.r),
        child: Container(
          height: 44.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: isOnline
                      ? ZipoColors.emerald
                      : const Color(0xFFB5B5C5),
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 10.w),
              if (!isOnline) ...[
                Text(
                  earnings,
                  style: TextStyle(
                    color: ZipoColors.textDark,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 5.w),
                Text(
                  'today',
                  style: TextStyle(
                    color: ZipoColors.textMuted,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ] else ...[
                Text(
                  'Online',
                  style: TextStyle(
                    color: ZipoColors.textDark,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 14.w),
                Text(
                  earnings,
                  style: TextStyle(
                    color: ZipoColors.primaryPurple,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const _StatTile({
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: ZipoColors.surfaceCard,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? ZipoColors.textDark,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: ZipoColors.textMuted,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopDownCarMarker extends StatelessWidget {
  final double angle;

  const _TopDownCarMarker({required this.angle});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 16.w,
        height: 28.h,
        decoration: BoxDecoration(
          color: const Color(0xFF1F1E30),
          borderRadius: BorderRadius.circular(6.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 5.h),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF4F4D68),
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
      ),
    );
  }
}

class _DriverMapPainter extends CustomPainter {
  final bool isOnline;

  const _DriverMapPainter({required this.isOnline});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.clipRect(Offset.zero & size);

    // Base map land color
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFEEEBF6),
    );

    // Water pond top-right (offline) / top-left (online)
    final waterPaint = Paint()..color = const Color(0xFFD6E6FF);
    canvas.drawCircle(
      Offset(isOnline ? w * 0.22 : w * 0.85, h * 0.04),
      w * 0.30,
      waterPaint,
    );

    // Mint green park blocks
    final parkPaint = Paint()..color = const Color(0xFFD7F2E7);
    if (!isOnline) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.06, h * 0.06, w * 0.20, h * 0.11),
          const Radius.circular(14),
        ),
        parkPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.72, h * 0.42, w * 0.24, h * 0.17),
          const Radius.circular(16),
        ),
        parkPaint,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.74, h * 0.06, w * 0.20, h * 0.11),
          const Radius.circular(14),
        ),
        parkPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.04, h * 0.42, w * 0.22, h * 0.16),
          const Radius.circular(16),
        ),
        parkPaint,
      );
    }

    // White road network
    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final thinRoadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    // Horizontal roads
    canvas.drawLine(Offset(0, h * 0.14), Offset(w, h * 0.14), thinRoadPaint);
    canvas.drawLine(Offset(0, h * 0.37), Offset(w, h * 0.37), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);

    // Vertical roads
    canvas.drawLine(Offset(w * 0.32, 0), Offset(w * 0.32, h), roadPaint);
    canvas.drawLine(Offset(w * 0.69, 0), Offset(w * 0.69, h), thinRoadPaint);

    // Diagonal avenue
    if (!isOnline) {
      canvas.drawLine(
        Offset(0, h * 0.54),
        Offset(w, h * 0.21),
        roadPaint,
      );
    } else {
      canvas.drawLine(
        Offset(0, h * 0.21),
        Offset(w, h * 0.53),
        roadPaint,
      );
    }

    // Surge demand heat circles when online
    if (isOnline) {
      _drawHeatZone(
        canvas,
        center: Offset(w * 0.29, h * 0.26),
        outerRadius: w * 0.21,
        color: const Color(0xFFE97272),
      );
      _drawHeatZone(
        canvas,
        center: Offset(w * 0.78, h * 0.40),
        outerRadius: w * 0.18,
        color: ZipoColors.driverBadgeAmber,
      );
    }
  }

  void _drawHeatZone(
    Canvas canvas, {
    required Offset center,
    required double outerRadius,
    required Color color,
  }) {
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = color.withValues(alpha: 0.24),
    );
    canvas.drawCircle(
      center,
      math.max(12, outerRadius * 0.58),
      Paint()..color = color.withValues(alpha: 0.32),
    );
  }

  @override
  bool shouldRepaint(covariant _DriverMapPainter oldDelegate) =>
      oldDelegate.isOnline != isOnline;
}
