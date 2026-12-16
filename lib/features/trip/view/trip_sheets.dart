import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uber_type_driver/features/trip/view_model/trip_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

/// Stage 1: New Ride Request bottom sheet
class RideRequestSheet extends StatelessWidget {
  final TripViewModel vm;

  const RideRequestSheet({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'New ride request',
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            SizedBox(
              width: 44.w,
              height: 44.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: vm.requestProgress,
                    strokeWidth: 3.2,
                    backgroundColor: ZipoColors.focusedOtpFill,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      ZipoColors.primaryPurple,
                    ),
                  ),
                  Text(
                    '${vm.requestSecondsLeft}',
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          vm.fare,
          style: TextStyle(
            color: ZipoColors.primaryPurple,
            fontSize: 34.sp,
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: -0.6,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Estimated earning ${vm.estimatedEarning} · ${vm.tripDistance} trip',
          style: TextStyle(
            color: ZipoColors.textMuted,
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: ZipoColors.surfaceCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              _RiderAvatar(initial: vm.riderInitial),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.riderName,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Text(
                          vm.riderRating,
                          style: TextStyle(
                            color: ZipoColors.textMuted,
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Icon(
                          Icons.star_rounded,
                          color: ZipoColors.driverBadgeAmber,
                          size: 14.sp,
                        ),
                        Text(
                          ' · ${vm.riderTrips} trips',
                          style: TextStyle(
                            color: ZipoColors.textMuted,
                            fontSize: 12.5.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: ZipoColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'Verified',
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
        SizedBox(height: 18.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                SizedBox(height: 4.h),
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ZipoColors.primaryPurple,
                      width: 3,
                    ),
                  ),
                ),
                SizedBox(
                  height: 36.h,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      4,
                      (_) => Container(
                        width: 2.w,
                        height: 4.h,
                        color: const Color(0xFFD5D4E2),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 11.w,
                  height: 11.w,
                  decoration: BoxDecoration(
                    color: ZipoColors.textDark,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ],
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PICKUP · ${vm.pickupMeta}',
                    style: TextStyle(
                      color: ZipoColors.textMuted,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    vm.pickupAddress,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'DROP-OFF · ${vm.dropoffMeta}',
                    style: TextStyle(
                      color: ZipoColors.textMuted,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    vm.dropoffAddress,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (vm.requestError != null) ...[
          SizedBox(height: 12.h),
          Text(
            vm.requestError!,
            style: TextStyle(
              color: ZipoColors.errorRed,
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        SizedBox(height: 22.h),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: SizedBox(
                height: 52.h,
                child: OutlinedButton(
                  onPressed: (vm.isBusy || vm.isDeclining)
                      ? null
                      : () => vm.declineRide(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ZipoColors.textDark,
                    side: const BorderSide(
                      color: ZipoColors.borderLight,
                      width: 1.4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: vm.isDeclining
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: ZipoColors.primaryPurple,
                          ),
                        )
                      : Text(
                          'Decline',
                          style: TextStyle(
                            color: ZipoColors.textDark,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              flex: 7,
              child: ZipoPrimaryButton(
                label: 'Accept',
                isLoading: vm.isBusy,
                onPressed: vm.isDeclining ? null : () => vm.acceptRide(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Stage 2: Navigate to Pickup bottom sheet
class NavigateToPickupSheet extends StatelessWidget {
  final TripViewModel vm;

  const NavigateToPickupSheet({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              vm.durationText.isNotEmpty ? vm.durationText : 'On the way',
              style: TextStyle(
                color: ZipoColors.textDark,
                fontSize: 23.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              vm.pickupMeta.isNotEmpty
                  ? '· ${vm.pickupMeta}'
                  : '· ${vm.tripDistance}',
              style: TextStyle(
                color: ZipoColors.textMuted,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        const _TripProgressTrack(progress: 0.25),
        SizedBox(height: 18.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: ZipoColors.surfaceCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              _RiderAvatar(initial: vm.riderInitial),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.riderName,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Pickup · ${vm.pickupAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ZipoColors.textMuted,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleIconAction(
                icon: Icons.call_outlined,
                backgroundColor: ZipoColors.primaryPurple,
                iconColor: Colors.white,
                onTap: () => vm.callRider(context),
              ),
              SizedBox(width: 8.w),
              _CircleIconAction(
                icon: Icons.chat_bubble_outline_rounded,
                backgroundColor: ZipoColors.surfaceLight,
                iconColor: ZipoColors.textDark,
                onTap: () => vm.openChat(context),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: ZipoColors.primaryPurple,
              size: 20.sp,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PICKUP',
                    style: TextStyle(
                      color: ZipoColors.textMuted,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    vm.pickupAddress,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 22.h),
        ZipoPrimaryButton(
          label: "I've arrived",
          isLoading: vm.isBusy,
          onPressed: () => vm.markArrived(context),
        ),
      ],
    );
  }
}

/// Stage 3: Arrived at Pickup bottom sheet (with 4-digit PIN entry)
class ArrivedAtPickupSheet extends StatefulWidget {
  final TripViewModel vm;

  const ArrivedAtPickupSheet({super.key, required this.vm});

  @override
  State<ArrivedAtPickupSheet> createState() => _ArrivedAtPickupSheetState();
}

class _ArrivedAtPickupSheetState extends State<ArrivedAtPickupSheet> {
  late final TextEditingController _pinController;
  late final FocusNode _pinFocusNode;

  @override
  void initState() {
    super.initState();
    _pinController = TextEditingController(text: widget.vm.pin);
    _pinFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final activeIndex =
        vm.pin.length < TripViewModel.pinLength ? vm.pin.length : 3;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Arrived at pickup',
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D6),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                vm.formattedFreeWait,
                style: TextStyle(
                  color: const Color(0xFF9E6200),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: ZipoColors.surfaceCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              _RiderAvatar(initial: vm.riderInitial),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.riderName,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      vm.pickupAddress,
                      style: TextStyle(
                        color: ZipoColors.textMuted,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleIconAction(
                icon: Icons.call_outlined,
                backgroundColor: ZipoColors.primaryPurple,
                iconColor: Colors.white,
                onTap: () => vm.callRider(context),
              ),
              SizedBox(width: 8.w),
              _CircleIconAction(
                icon: Icons.chat_bubble_outline_rounded,
                backgroundColor: ZipoColors.surfaceLight,
                iconColor: ZipoColors.textDark,
                onTap: () => vm.openChat(context),
              ),
            ],
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          'Enter rider PIN',
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12.h),
        Stack(
          children: [
            // Hidden numeric text field to drive native keyboard smoothly
            SizedBox(
              height: 60.h,
              child: Opacity(
                opacity: 0.0,
                child: TextField(
                  controller: _pinController,
                  focusNode: _pinFocusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(TripViewModel.pinLength),
                  ],
                  onChanged: vm.updatePin,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _pinFocusNode.requestFocus(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(TripViewModel.pinLength, (index) {
                  final char =
                      index < vm.pin.length ? vm.pin[index] : '';
                  final isFocused = index == activeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 72.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      color: isFocused
                          ? ZipoColors.focusedOtpFill
                          : ZipoColors.surfaceInput,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isFocused
                            ? ZipoColors.primaryPurple
                            : Colors.transparent,
                        width: 1.8,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: char.isNotEmpty
                        ? Text(
                            char,
                            style: TextStyle(
                              color: ZipoColors.textDark,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : isFocused
                            ? Container(
                                width: 2.w,
                                height: 22.h,
                                color: ZipoColors.primaryPurple,
                              )
                            : const SizedBox.shrink(),
                  );
                }),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          vm.pinError ??
              'Ask ${vm.riderName.isNotEmpty ? vm.riderName : 'the rider'} for the 4-digit PIN to start the trip',
          style: TextStyle(
            color:
                vm.pinError != null ? ZipoColors.errorRed : ZipoColors.textMuted,
            fontSize: 12.sp,
            fontWeight:
                vm.pinError != null ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        SizedBox(height: 18.h),
        ZipoPrimaryButton(
          label: 'Start trip',
          isLoading: vm.isBusy,
          onPressed: () => vm.startTrip(context),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: OutlinedButton.icon(
            onPressed: () => vm.callRider(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: ZipoColors.textDark,
              side: const BorderSide(
                color: ZipoColors.borderLight,
                width: 1.3,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
            icon: Icon(
              Icons.call_outlined,
              size: 18.sp,
              color: ZipoColors.textDark,
            ),
            label: Text(
              'Call rider',
              style: TextStyle(
                color: ZipoColors.textDark,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Center(
          child: TextButton(
            onPressed: () => vm.cancelTrip(context),
            child: Text(
              'Cancel trip',
              style: TextStyle(
                color: ZipoColors.errorRed,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Stage 4: Trip in Progress bottom sheet
class TripInProgressSheet extends StatelessWidget {
  final TripViewModel vm;

  const TripInProgressSheet({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              vm.durationText.isNotEmpty ? vm.durationText : 'In progress',
              style: TextStyle(
                color: ZipoColors.textDark,
                fontSize: 23.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              '· ${vm.tripDistance}',
              style: TextStyle(
                color: ZipoColors.textMuted,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        const _TripProgressTrack(progress: 0.62),
        SizedBox(height: 18.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: ZipoColors.surfaceCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              _RiderAvatar(initial: vm.riderInitial),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.paymentMethod.isNotEmpty
                          ? '${vm.riderName} · ${vm.paymentMethod}'
                          : vm.riderName,
                      style: TextStyle(
                        color: ZipoColors.textDark,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Drop · ${vm.dropoffAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ZipoColors.textMuted,
                        fontSize: 12.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleIconAction(
                icon: Icons.call_outlined,
                backgroundColor: ZipoColors.surfaceLight,
                iconColor: ZipoColors.primaryPurple,
                onTap: () => vm.callRider(context),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: () => vm.showQuickActionMessage(
                    context,
                    'Emergency SOS support alerted',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFE5E5),
                    foregroundColor: ZipoColors.errorRed,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  icon: Icon(
                    Icons.verified_user_outlined,
                    size: 18.sp,
                    color: ZipoColors.errorRed,
                  ),
                  label: Text(
                    'SOS',
                    style: TextStyle(
                      color: ZipoColors.errorRed,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: SizedBox(
                height: 48.h,
                child: OutlinedButton.icon(
                  onPressed: () => vm.showQuickActionMessage(
                    context,
                    'Live trip status link copied',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ZipoColors.textDark,
                    side: const BorderSide(
                      color: ZipoColors.borderLight,
                      width: 1.3,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  icon: Icon(
                    Icons.ios_share_rounded,
                    size: 18.sp,
                    color: ZipoColors.textDark,
                  ),
                  label: Text(
                    'Share status',
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        SizedBox(
          width: double.infinity,
          height: 54.h,
          child: ElevatedButton(
            onPressed: vm.isBusy ? null : () => vm.endTrip(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: ZipoColors.appleDark,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  ZipoColors.appleDark.withValues(alpha: 0.7),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
            child: vm.isBusy
                ? SizedBox(
                    width: 22.w,
                    height: 22.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'End trip',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _RiderAvatar extends StatelessWidget {
  final String initial;

  const _RiderAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: const BoxDecoration(
        color: ZipoColors.primaryPurple,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CircleIconAction extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleIconAction({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38.w,
          height: 38.w,
          child: Icon(icon, color: iconColor, size: 18.sp),
        ),
      ),
    );
  }
}

class _TripProgressTrack extends StatelessWidget {
  final double progress;

  const _TripProgressTrack({required this.progress});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final thumbOffset = (constraints.maxWidth - 14.w) * progress;
        return SizedBox(
          height: 14.w,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 5.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7E6F2),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Container(
                height: 5.h,
                width: constraints.maxWidth * progress,
                decoration: BoxDecoration(
                  color: ZipoColors.primaryPurple,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Positioned(
                left: thumbOffset,
                child: Container(
                  width: 14.w,
                  height: 14.w,
                  decoration: BoxDecoration(
                    color: ZipoColors.primaryPurple,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.2),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
