import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/settings_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/SettingsScreen';

  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel()..loadSettings();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showChoiceSheet({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZipoColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ZipoColors.borderLight,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                title,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              ...options.map(
                (option) => ListTile(
                  title: Text(
                    option,
                    style: TextStyle(
                      color: ZipoColors.textDark,
                      fontSize: 15.sp,
                      fontWeight: option == current
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: option == current
                      ? const Icon(
                          Icons.check_rounded,
                          color: ZipoColors.primaryPurple,
                        )
                      : null,
                  onTap: () {
                    onSelected(option);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            child: Consumer<SettingsViewModel>(
              builder: (context, vm, _) {
                return Padding(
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
                              'Settings',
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

                      // Preferences
                      Text(
                        'Preferences',
                        style: TextStyle(
                          color: ZipoColors.textMuted,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Column(
                          children: [
                            _SettingsToggleRow(
                              icon: Icons.notifications_none_rounded,
                              title: 'Ride request sound',
                              value: vm.rideRequestSound,
                              onChanged: vm.setRideRequestSound,
                            ),
                            _SettingsToggleRow(
                              icon: Icons.visibility_off_outlined,
                              title: 'Night mode',
                              value: vm.nightMode,
                              onChanged: vm.setNightMode,
                            ),
                            _SettingsToggleRow(
                              icon: Icons.navigation_outlined,
                              title: 'Auto navigation',
                              value: vm.autoNavigation,
                              onChanged: vm.setAutoNavigation,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22.h),

                      // General
                      Text(
                        'General',
                        style: TextStyle(
                          color: ZipoColors.textMuted,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: ZipoColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Column(
                          children: [
                            _SettingsActionRow(
                              icon: Icons.language_rounded,
                              title: 'Language',
                              trailingText: vm.selectedLanguage,
                              onTap: () => _showChoiceSheet(
                                title: 'Select language',
                                options: SettingsViewModel.languages,
                                current: vm.selectedLanguage,
                                onSelected: vm.setLanguage,
                              ),
                            ),
                            _SettingsActionRow(
                              icon: Icons.navigation_outlined,
                              title: 'Navigation app',
                              trailingText: vm.selectedNavApp,
                              onTap: () => _showChoiceSheet(
                                title: 'Navigation app',
                                options: SettingsViewModel.navApps,
                                current: vm.selectedNavApp,
                                onSelected: vm.setNavApp,
                              ),
                            ),
                            _SettingsActionRow(
                              icon: Icons.info_outline_rounded,
                              title: 'Terms & conditions',
                              showChevron: true,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('XLIV GO Driver Terms & Conditions'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Log out row
                      InkWell(
                        onTap: () => vm.logout(context),
                        borderRadius: BorderRadius.circular(14.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          child: Row(
                            children: [
                              Container(
                                width: 42.w,
                                height: 42.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFE5E5),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.logout_rounded,
                                  color: ZipoColors.errorRed,
                                  size: 19.sp,
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Text(
                                'Log out',
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 20.h),
                          child: Text(
                            'XLIV GO Driver v2.4.0',
                            style: TextStyle(
                              color: ZipoColors.textMuted,
                              fontSize: 12.sp,
                            ),
                          ),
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

class _SettingsToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: ZipoColors.primaryPurple, size: 17.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: ZipoColors.textDark,
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: ZipoColors.primaryPurple,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFDCDCE6),
          ),
        ],
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback onTap;

  const _SettingsActionRow({
    required this.icon,
    required this.title,
    this.trailingText,
    this.showChevron = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: ZipoColors.primaryPurple, size: 17.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: TextStyle(
                  color: ZipoColors.textMuted,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: ZipoColors.textMuted,
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }
}
