import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/bank_details_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class BankDetailsScreen extends StatefulWidget {
  static const routeName = '/BankDetailsScreen';

  const BankDetailsScreen({super.key});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  late final BankDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BankDetailsViewModel()..loadBankDetails();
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
            child: Consumer<BankDetailsViewModel>(
              builder: (context, vm, _) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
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
                                      'Bank details',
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
                                'Payouts are sent every Monday',
                                style: TextStyle(
                                  color: ZipoColors.textMuted,
                                  fontSize: 13.5.sp,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              _BankField(
                                label: 'Account holder name',
                                icon: Icons.person_outline_rounded,
                                controller: vm.holderNameController,
                              ),
                              SizedBox(height: 14.h),
                              _BankField(
                                label: 'Bank name',
                                icon: Icons.account_balance_wallet_outlined,
                                controller: vm.bankNameController,
                                textCapitalization: TextCapitalization.words,
                              ),
                              SizedBox(height: 14.h),
                              _BankField(
                                label: 'Account number',
                                icon: Icons.account_balance_outlined,
                                controller: vm.accountNumberController,
                              ),
                              SizedBox(height: 14.h),
                              _BankField(
                                label: 'IFSC code',
                                icon: Icons.local_offer_outlined,
                                controller: vm.ifscController,
                                textCapitalization:
                                    TextCapitalization.characters,
                              ),
                              SizedBox(height: 14.h),
                              _BankField(
                                label: 'UPI ID (optional)',
                                icon: Icons.call_outlined,
                                controller: vm.upiController,
                              ),
                              SizedBox(height: 20.h),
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
                              SizedBox(height: 16.h),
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
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                        child: ZipoPrimaryButton(
                          label: 'Save bank details',
                          isLoading: vm.isSaving,
                          onPressed: () => vm.saveBankDetails(context),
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

class _BankField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextCapitalization textCapitalization;

  const _BankField({
    required this.label,
    required this.icon,
    required this.controller,
    this.textCapitalization = TextCapitalization.none,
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
          textCapitalization: textCapitalization,
          cursorColor: ZipoColors.primaryPurple,
          style: TextStyle(
            color: ZipoColors.textDark,
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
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
