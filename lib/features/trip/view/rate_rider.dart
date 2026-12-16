import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/trip/view_model/rate_rider_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class RateRiderScreen extends StatefulWidget {
  static const routeName = '/RateRiderScreen';

  const RateRiderScreen({super.key});

  @override
  State<RateRiderScreen> createState() => _RateRiderScreenState();
}

class _RateRiderScreenState extends State<RateRiderScreen> {
  late final RateRiderViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RateRiderViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['riderName'] != null) {
        _viewModel.init(riderName: args['riderName']?.toString());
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
            child: Consumer<RateRiderViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Column(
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
                                      'Rate your rider',
                                      style: TextStyle(
                                        color: ZipoColors.textDark,
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 30.h),
                              Container(
                                width: 82.w,
                                height: 82.w,
                                decoration: const BoxDecoration(
                                  color: ZipoColors.primaryPurple,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  vm.riderInitial,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 34.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(height: 18.h),
                              Text(
                                'How was ${vm.riderFirstName}?',
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Your feedback keeps the community safe',
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 13.sp,
                                ),
                              ),
                              SizedBox(height: 22.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (index) {
                                  final starNumber = index + 1;
                                  final isFilled = starNumber <= vm.rating;
                                  return GestureDetector(
                                    onTap: () => vm.setRating(starNumber),
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 5.w),
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: 38.sp,
                                        color: isFilled
                                            ? ZipoColors.driverBadgeAmber
                                            : const Color(0xFFE2E2EC),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              SizedBox(height: 26.h),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Wrap(
                                  spacing: 10.w,
                                  runSpacing: 10.h,
                                  children: RateRiderViewModel.feedbackTags
                                      .map((tag) {
                                    final isSelected =
                                        vm.selectedTags.contains(tag);
                                    return GestureDetector(
                                      onTap: () => vm.toggleTag(tag),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 150),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 10.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? ZipoColors.primaryPurple
                                              : ZipoColors.surfaceCard,
                                          borderRadius:
                                              BorderRadius.circular(22.r),
                                        ),
                                        child: Text(
                                          tag,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : ZipoColors.textDark,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              SizedBox(height: 24.h),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Add a comment',
                                  style: TextStyle(
                                    color: ZipoColors.textLabel,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              TextField(
                                controller: vm.commentController,
                                maxLines: 4,
                                cursorColor: ZipoColors.primaryPurple,
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 14.sp,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Optional feedback...',
                                  hintStyle: TextStyle(
                                    color: ZipoColors.textMuted
                                        .withValues(alpha: 0.75),
                                    fontSize: 14.sp,
                                  ),
                                  filled: true,
                                  fillColor: ZipoColors.surfaceLight,
                                  contentPadding: EdgeInsets.all(14.w),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: const BorderSide(
                                      color: ZipoColors.borderLight,
                                      width: 1.3,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: const BorderSide(
                                      color: ZipoColors.primaryPurple,
                                      width: 1.8,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 14.h),
                        child: Column(
                          children: [
                            ZipoPrimaryButton(
                              label: 'Submit rating',
                              onPressed: () => vm.onSubmitRating(context),
                            ),
                            SizedBox(height: 8.h),
                            TextButton(
                              onPressed: () => vm.onSkip(context),
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
