import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view/account.dart';
import 'package:uber_type_driver/features/dashboard/view_model/dashboard_view_model.dart';
import 'package:uber_type_driver/features/earnings/view/earnings.dart';
import 'package:uber_type_driver/features/home/view/home.dart';
import 'package:uber_type_driver/features/inbox/view/inbox.dart';
import 'package:uber_type_driver/helpers/fcm_helper.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = '/DashboardScreen';

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FcmHelper.openPendingRideIfAny();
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
        child: Consumer<DashboardViewModel>(
          builder: (context, vm, _) {
            return Scaffold(
              backgroundColor: ZipoColors.surfaceLight,
              body: IndexedStack(
                index: vm.currentIndex,
                children: [
                  HomeScreen(
                    onOpenNotifications: () => vm.setTab(2),
                    onOpenAccount: () => vm.setTab(3),
                  ),
                  const EarningsScreen(),
                  const InboxScreen(),
                  AccountScreen(
                    onOpenEarningsTab: () => vm.setTab(1),
                  ),
                ],
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: ZipoColors.surfaceLight,
                  border: Border(
                    top: BorderSide(
                      color: ZipoColors.borderLight,
                      width: 1,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 64.h,
                    child: Row(
                      children: [
                        _DashboardTabItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: 'Home',
                          isSelected: vm.currentIndex == 0,
                          onTap: () => vm.setTab(0),
                        ),
                        _DashboardTabItem(
                          icon: Icons.bar_chart_rounded,
                          activeIcon: Icons.bar_chart_rounded,
                          label: 'Earnings',
                          isSelected: vm.currentIndex == 1,
                          onTap: () => vm.setTab(1),
                        ),
                        _DashboardTabItem(
                          icon: Icons.notifications_none_rounded,
                          activeIcon: Icons.notifications_rounded,
                          label: 'Inbox',
                          isSelected: vm.currentIndex == 2,
                          onTap: () => vm.setTab(2),
                        ),
                        _DashboardTabItem(
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          label: 'Account',
                          isSelected: vm.currentIndex == 3,
                          onTap: () => vm.setTab(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DashboardTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? ZipoColors.primaryPurple : ZipoColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: color,
              size: 23.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
