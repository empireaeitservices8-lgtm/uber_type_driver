import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/register/view_model/register_bank_details_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class RegisterBankDetailsScreen extends StatefulWidget {
  static const routeName = '/RegisterBankDetailsScreen';

  const RegisterBankDetailsScreen({super.key});

  @override
  State<RegisterBankDetailsScreen> createState() =>
      _RegisterBankDetailsScreenState();
}

class _RegisterBankDetailsScreenState extends State<RegisterBankDetailsScreen> {
  late final RegisterBankDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RegisterBankDetailsViewModel();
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
            child: Consumer<RegisterBankDetailsViewModel>(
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
                                title: 'Bank details',
                                currentStep: 4,
                                totalSteps: 4,
                              ),
                              SizedBox(height: 18.h),
                              Text(
                                'Payouts are sent every Monday',
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 13.5.sp,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              _RegisterBankField(
                                label: 'Account holder name',
                                hint: 'Enter account holder name',
                                icon: Icons.person_outline_rounded,
                                controller: vm.holderNameController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 14.h),
                              _RegisterBankField(
                                label: 'Bank name',
                                hint: 'Enter bank name',
                                icon: Icons.account_balance_wallet_outlined,
                                controller: vm.bankNameController,
                                textCapitalization: TextCapitalization.words,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 14.h),
                              _RegisterBankField(
                                label: 'Account number',
                                hint: 'Enter account number',
                                icon: Icons.account_balance_outlined,
                                controller: vm.accountNumberController,
                                keyboardType: TextInputType.number,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 14.h),
                              _RegisterBankField(
                                label: 'IFSC code',
                                hint: 'HDFC0001234',
                                icon: Icons.local_offer_outlined,
                                controller: vm.ifscController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 14.h),
                              _RegisterBankField(
                                label: 'UPI ID (optional)',
                                hint: 'daniel@upi',
                                icon: Icons.call_outlined,
                                controller: vm.upiController,
                                textInputAction: TextInputAction.done,
                                onChanged: vm.onFieldChanged,
                              ),
                              SizedBox(height: 18.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(14.w),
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
                                            'Your details are encrypted',
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'We never share them with riders',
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
                              SizedBox(height: 14.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Set as primary account',
                                    style: TextStyle(
                                      color: ZipoColors.textDark,
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Switch(
                                    value: vm.isPrimaryAccount,
                                    onChanged: vm.setPrimaryAccount,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: ZipoColors.primaryPurple,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: const Color(0xFFDCDCE6),
                                  ),
                                ],
                              ),
                              if (vm.errorMessage != null) ...[
                                SizedBox(height: 8.h),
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
                          label: 'Submit for review',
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

class _RegisterBankField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;

  const _RegisterBankField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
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
          onChanged: onChanged,
          cursorColor: ZipoColors.primaryPurple,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: ZipoColors.textMuted.withValues(alpha: 0.75),
              fontSize: 14.sp,
            ),
            prefixIcon: Icon(
              icon,
              color: ZipoColors.textLabel.withValues(alpha: 0.75),
              size: 19.sp,
            ),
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
