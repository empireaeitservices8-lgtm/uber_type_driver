import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/register/view_model/vehicle_details_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class VehicleDetailsScreen extends StatefulWidget {
  static const routeName = '/VehicleDetailsScreen';

  const VehicleDetailsScreen({super.key});

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  late final VehicleDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VehicleDetailsViewModel();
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
            child: Consumer<VehicleDetailsViewModel>(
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ZipoStepHeader(
                                title: 'Your vehicle',
                                currentStep: 3,
                                totalSteps: 4,
                              ),
                              SizedBox(height: 22.h),
                              Text(
                                'Vehicle type',
                                style: TextStyle(
                                  color: ZipoColors.textLabel,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                children: VehicleTypeOption.values.map((type) {
                                  final isSelected =
                                      vm.selectedVehicleType == type;
                                  final isLast =
                                      type == VehicleTypeOption.values.last;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: isLast ? 0 : 10.w,
                                      ),
                                      child: _VehicleTypeCard(
                                        option: type,
                                        isSelected: isSelected,
                                        onTap: () => vm.selectVehicleType(type),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 18.h),
                              _VehicleInputField(
                                label: 'Make & model',
                                hint: 'Toyota Camry',
                                icon: Icons.directions_car_outlined,
                                controller: vm.makeModelController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _VehicleInputField(
                                      label: 'Year',
                                      hint: '2022',
                                      controller: vm.yearController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(4),
                                      ],
                                      onChanged: vm.onFieldChanged,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _VehicleInputField(
                                      label: 'Colour',
                                      hint: 'White',
                                      controller: vm.colourController,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      onChanged: vm.onFieldChanged,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              _VehicleInputField(
                                label: 'Number plate',
                                hint: 'KL 11 AB 1234',
                                icon: Icons.local_offer_outlined,
                                controller: vm.numberPlateController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 18.h),
                              Text(
                                'Seats',
                                style: TextStyle(
                                  color: ZipoColors.textLabel,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                children: VehicleDetailsViewModel.seatOptions
                                    .map((seats) {
                                  final isSelected = vm.selectedSeats == seats;
                                  final isLast = seats ==
                                      VehicleDetailsViewModel.seatOptions.last;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: isLast ? 0 : 10.w,
                                      ),
                                      child: _SeatOptionChip(
                                        label: seats,
                                        isSelected: isSelected,
                                        onTap: () => vm.selectSeats(seats),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 18.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: ZipoColors.emeraldSoft,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      color: ZipoColors.emerald,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Vehicles are checked within 24 hours',
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'We will notify you once approved',
                                            style: TextStyle(
                                              color: ZipoColors.textLabel,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (vm.errorMessage != null) ...[
                                SizedBox(height: 10.h),
                                Text(
                                  vm.errorMessage!,
                                  style: TextStyle(
                                    color: ZipoColors.errorRed,
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
                        child: ZipoPrimaryButton(
                          label: 'Continue',
                          isLoading: vm.isSubmitting,
                          onPressed: () => vm.onSubmitForReview(context),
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

class _VehicleTypeCard extends StatelessWidget {
  final VehicleTypeOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleTypeCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 76.h,
        decoration: BoxDecoration(
          color:
              isSelected ? ZipoColors.focusedOtpFill : ZipoColors.surfaceCard,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color:
                isSelected ? ZipoColors.primaryPurple : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              option.icon,
              color:
                  isSelected ? ZipoColors.primaryPurple : ZipoColors.textLabel,
              size: 22.sp,
            ),
            SizedBox(height: 6.h),
            Text(
              option.label,
              style: TextStyle(
                color: ZipoColors.textDark,
                fontSize: 13.5.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatOptionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeatOptionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 46.h,
        decoration: BoxDecoration(
          color:
              isSelected ? ZipoColors.focusedOtpFill : ZipoColors.surfaceCard,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color:
                isSelected ? ZipoColors.primaryPurple : Colors.transparent,
            width: 1.6,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _VehicleInputField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData? icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  const _VehicleInputField({
    required this.label,
    required this.hint,
    this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: ZipoColors.textLabel,
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          cursorColor: ZipoColors.primaryPurple,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: ZipoColors.textMuted.withValues(alpha: 0.75),
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: icon != null
                ? Icon(
                    icon,
                    color: ZipoColors.textLabel.withValues(alpha: 0.75),
                    size: 20.sp,
                  )
                : null,
            filled: true,
            fillColor: ZipoColors.surfaceLight,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 15.h,
            ),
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
      ],
    );
  }
}
