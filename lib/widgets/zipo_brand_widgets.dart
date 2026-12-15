import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared Zipo Driver brand colors matching the onboarding & auth design.
class ZipoColors {
  ZipoColors._();

  static const Color darkBg = Color(0xFF1A1440);
  static const Color darkBgBlob = Color(0xFF2B2168);
  static const Color darkRoad = Color(0xFF251E54);
  static const Color darkRoadDash = Color(0xFF47407A);

  static const Color primaryPurple = Color(0xFF724AF6);
  static const Color primaryPurpleDark = Color(0xFF5D35E8);
  static const Color lavenderAccent = Color(0xFFA78BFA);
  static const Color mutedLavender = Color(0xFFB8B3D0);

  static const Color driverBadgeAmber = Color(0xFFF4B01E);
  static const Color coinGreen = Color(0xFF29C78F);
  static const Color emerald = Color(0xFF14B88A);
  static const Color emeraldSoft = Color(0xFFE3F9F2);
  static const Color errorRed = Color(0xFFE5484D);

  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceInput = Color(0xFFF4F4F9);
  static const Color surfaceCard = Color(0xFFF6F6FA);
  static const Color surfaceKeypad = Color(0xFFF6F5FB);
  static const Color focusedOtpFill = Color(0xFFEFEAFF);

  static const Color textDark = Color(0xFF12121D);
  static const Color textMuted = Color(0xFF8B8B9E);
  static const Color textLabel = Color(0xFF4A4A5A);
  static const Color borderLight = Color(0xFFE5E5EE);
  static const Color appleDark = Color(0xFF111122);
}

/// Zipo [Z] logo + wordmark + DRIVER amber pill badge.
class ZipoBrandHeader extends StatelessWidget {
  final double scale;
  final bool center;

  const ZipoBrandHeader({
    super.key,
    this.scale = 1.0,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment:
          center ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Container(
          width: 36.w * scale,
          height: 36.w * scale,
          decoration: BoxDecoration(
            color: ZipoColors.primaryPurple,
            borderRadius: BorderRadius.circular(10.r * scale),
          ),
          alignment: Alignment.center,
          child: Text(
            'X',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp * scale,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
        SizedBox(width: 10.w * scale),
        Text(
          'XLIV GO',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(width: 10.w * scale),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10.w * scale,
            vertical: 4.h * scale,
          ),
          decoration: BoxDecoration(
            color: ZipoColors.driverBadgeAmber,
            borderRadius: BorderRadius.circular(20.r * scale),
          ),
          child: Text(
            'DRIVER',
            style: TextStyle(
              color: ZipoColors.darkBg,
              fontSize: 10.sp * scale,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}

/// Rounded light-grey square back button used on auth screens.
class ZipoBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const ZipoBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZipoColors.surfaceInput,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Icon(
            Icons.chevron_left_rounded,
            color: ZipoColors.textDark,
            size: 24.sp,
          ),
        ),
      ),
    );
  }
}

/// Reusable top header + step progress bar for registration steps (1..3).
class ZipoStepHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;

  const ZipoStepHeader({
    super.key,
    required this.title,
    required this.currentStep,
    this.totalSteps = 3,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep / totalSteps).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        SizedBox(
          height: 40.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ZipoBackButton(onTap: onBack),
              ),
              Text(
                title,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          'Step $currentStep of $totalSteps',
          style: TextStyle(
            color: ZipoColors.primaryPurple,
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4.5.h,
            backgroundColor: const Color(0xFFEBE8F8),
            valueColor: const AlwaysStoppedAnimation<Color>(
              ZipoColors.primaryPurple,
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-width pill-shaped primary purple button.
class ZipoPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const ZipoPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ZipoColors.primaryPurple,
          disabledBackgroundColor:
              ZipoColors.primaryPurple.withValues(alpha: 0.55),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

/// Background decoration painter for the dark indigo screens (blobs + curved dashed road).
class ZipoDarkBackgroundPainter extends CustomPainter {
  final bool showRoad;

  const ZipoDarkBackgroundPainter({this.showRoad = true});

  @override
  void paint(Canvas canvas, Size size) {
    final blobPaint = Paint()
      ..color = ZipoColors.darkBgBlob.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    // Top-right soft circle
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.16),
      size.width * 0.48,
      blobPaint,
    );

    // Bottom-left soft circle
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.68),
      size.width * 0.42,
      blobPaint..color = ZipoColors.darkBgBlob.withValues(alpha: 0.52),
    );

    if (!showRoad) return;

    // Curved dark road band
    final roadPath = Path()
      ..moveTo(-20, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.67,
        size.width + 20,
        size.height * 0.58,
      );

    final roadPaint = Paint()
      ..color = ZipoColors.darkRoad.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(roadPath, roadPaint);

    // Dashed road center line
    final dashPaint = Paint()
      ..color = ZipoColors.darkRoadDash.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (final metric in roadPath.computeMetrics()) {
      double distance = 0;
      const double dashLength = 14;
      const double gapLength = 14;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), dashPaint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZipoDarkBackgroundPainter oldDelegate) =>
      oldDelegate.showRoad != showRoad;
}

/// Vector stylized side-view white Zipo car used in Splash and Onboarding.
class ZipoCarWidget extends StatelessWidget {
  final double width;

  const ZipoCarWidget({super.key, this.width = 230});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * 0.52),
      painter: _ZipoCarPainter(),
    );
  }
}

class _ZipoCarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ground shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.86,
        height: h * 0.14,
      ),
      shadowPaint,
    );

    // Cabin / roof
    final cabinPath = Path()
      ..moveTo(w * 0.17, h * 0.44)
      ..lineTo(w * 0.28, h * 0.10)
      ..quadraticBezierTo(w * 0.30, h * 0.06, w * 0.36, h * 0.06)
      ..lineTo(w * 0.65, h * 0.06)
      ..quadraticBezierTo(w * 0.71, h * 0.06, w * 0.74, h * 0.12)
      ..lineTo(w * 0.84, h * 0.44)
      ..close();

    final bodyPaint = Paint()..color = const Color(0xFFF7F7FC);
    canvas.drawPath(cabinPath, bodyPaint);

    // Rear window
    final rearWindow = Path()
      ..moveTo(w * 0.24, h * 0.40)
      ..lineTo(w * 0.32, h * 0.14)
      ..lineTo(w * 0.51, h * 0.14)
      ..lineTo(w * 0.51, h * 0.40)
      ..close();

    // Front window
    final frontWindow = Path()
      ..moveTo(w * 0.55, h * 0.14)
      ..lineTo(w * 0.68, h * 0.14)
      ..lineTo(w * 0.77, h * 0.40)
      ..lineTo(w * 0.55, h * 0.40)
      ..close();

    final windowPaint = Paint()..color = const Color(0xFF474463);
    canvas.drawPath(rearWindow, windowPaint);
    canvas.drawPath(frontWindow, windowPaint);

    // Lower car body
    final lowerBodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.02, h * 0.41, w * 0.96, h * 0.39),
      topLeft: Radius.circular(h * 0.14),
      topRight: Radius.circular(h * 0.20),
      bottomLeft: Radius.circular(h * 0.16),
      bottomRight: Radius.circular(h * 0.16),
    );
    canvas.drawRRect(lowerBodyRect, bodyPaint);

    // Purple accent stripe
    final stripePaint = Paint()..color = ZipoColors.primaryPurple;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.02, h * 0.58, w * 0.96, h * 0.06),
      stripePaint,
    );

    // Amber headlight
    final headlightPaint = Paint()..color = ZipoColors.driverBadgeAmber;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.89, h * 0.48, w * 0.09, h * 0.085),
        Radius.circular(h * 0.04),
      ),
      headlightPaint,
    );

    // Wheels
    _drawWheel(canvas, Offset(w * 0.24, h * 0.77), h * 0.20);
    _drawWheel(canvas, Offset(w * 0.74, h * 0.77), h * 0.20);
  }

  void _drawWheel(Canvas canvas, Offset center, double radius) {
    final tirePaint = Paint()..color = const Color(0xFF1F1E2E);
    final rimPaint = Paint()..color = const Color(0xFF6B6A82);
    final hubPaint = Paint()..color = const Color(0xFF3E3D52);

    canvas.drawCircle(center, radius, tirePaint);
    canvas.drawCircle(center, radius * 0.55, rimPaint);
    canvas.drawCircle(center, radius * 0.22, hubPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Floating circular rupee coin badge.
class RupeeCoinBadge extends StatelessWidget {
  final Color backgroundColor;
  final Color symbolColor;
  final double size;

  const RupeeCoinBadge({
    super.key,
    required this.backgroundColor,
    required this.symbolColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '₹',
        style: TextStyle(
          color: symbolColor,
          fontSize: size * 0.46,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }
}

/// Confirmation dialog shown before logging out from Account or Settings.
Future<bool> showLogoutConfirmationDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: ZipoColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(22.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE5E5),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.logout_rounded,
                  color: ZipoColors.errorRed,
                  size: 26.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Log out?',
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Are you sure you want to log out of your XLIV GO Driver account?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ZipoColors.textMuted,
                  fontSize: 13.5.sp,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 22.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ZipoColors.textDark,
                        side: const BorderSide(color: ZipoColors.borderLight),
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ZipoColors.errorRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Text(
                        'Log out',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result == true;
}
