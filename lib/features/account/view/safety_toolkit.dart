import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/safety_toolkit_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class SafetyToolkitScreen extends StatefulWidget {
  static const routeName = '/SafetyToolkitScreen';

  const SafetyToolkitScreen({super.key});

  @override
  State<SafetyToolkitScreen> createState() => _SafetyToolkitScreenState();
}

class _SafetyToolkitScreenState extends State<SafetyToolkitScreen> {
  late final SafetyToolkitViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SafetyToolkitViewModel()..loadTrustedContacts();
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
            child: Consumer<SafetyToolkitViewModel>(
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
                              'Safety toolkit',
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        'Tools to help you stay safe on every trip',
                        style: TextStyle(
                          color: ZipoColors.textMuted,
                          fontSize: 13.5.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Emergency help SOS card
                      GestureDetector(
                        onLongPress: () {
                          HapticFeedback.heavyImpact();
                          vm.triggerEmergencySos(context);
                        },
                        onTap: () => vm.onToolTap(
                          context,
                          'Hold SOS for 3 seconds in an emergency',
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE5E5),
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52.w,
                                height: 52.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.errorRed,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'SOS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Emergency help',
                                      style: TextStyle(
                                        color: ZipoColors.textDark,
                                        fontSize: 15.5.sp,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      'Call 112 and share your live location',
                                      style: TextStyle(
                                        color: ZipoColors.textLabel,
                                        fontSize: 12.5.sp,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      'Tap and hold for 3 seconds',
                                      style: TextStyle(
                                        color: ZipoColors.errorRed,
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Safety tools list
                      ...List.generate(vm.tools.length, (index) {
                        final tool = vm.tools[index];
                        final isLast = index == vm.tools.length - 1;
                        return Column(
                          children: [
                            InkWell(
                              onTap: () => vm.onToolTap(context, tool.title),
                              borderRadius: BorderRadius.circular(14.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 13.h),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42.w,
                                      height: 42.w,
                                      decoration: BoxDecoration(
                                        color: tool.iconBgColor,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        tool.icon,
                                        color: tool.iconColor,
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tool.title,
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            tool.subtitle,
                                            style: TextStyle(
                                              color: ZipoColors.textMuted,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: ZipoColors.textMuted,
                                      size: 20.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              Padding(
                                padding: EdgeInsets.only(left: 56.w),
                                child: const Divider(
                                  color: ZipoColors.borderLight,
                                  height: 1,
                                ),
                              ),
                          ],
                        );
                      }),
                      SizedBox(height: 20.h),

                      // 24/7 driver support card
                      InkWell(
                        onTap: () => vm.onToolTap(
                          context,
                          'Connecting to 24/7 driver support...',
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: ZipoColors.focusedOtpFill,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                color: ZipoColors.primaryPurple,
                                size: 22.sp,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '24/7 driver support',
                                      style: TextStyle(
                                        color: ZipoColors.textDark,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      'Reach our team any time during a trip',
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
                      ),
                      SizedBox(height: 24.h),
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
