import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/earnings/view_model/trip_history_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class TripHistoryScreen extends StatefulWidget {
  static const routeName = '/TripHistoryScreen';

  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  late final TripHistoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TripHistoryViewModel();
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
            child: Consumer<TripHistoryViewModel>(
              builder: (context, vm, _) {
                final trips = vm.filteredTrips;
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
                              'Trip history',
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            isSelected: vm.filter == TripHistoryFilter.all,
                            onTap: () => vm.setFilter(TripHistoryFilter.all),
                          ),
                          SizedBox(width: 8.w),
                          _FilterChip(
                            label: 'Completed',
                            isSelected:
                                vm.filter == TripHistoryFilter.completed,
                            onTap: () =>
                                vm.setFilter(TripHistoryFilter.completed),
                          ),
                          SizedBox(width: 8.w),
                          _FilterChip(
                            label: 'Cancelled',
                            isSelected:
                                vm.filter == TripHistoryFilter.cancelled,
                            onTap: () =>
                                vm.setFilter(TripHistoryFilter.cancelled),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),
                      Expanded(
                        child: trips.isEmpty
                            ? Center(
                                child: Text(
                                  'No trips yet',
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 24.h),
                                itemCount: trips.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  return _TripHistoryCard(item: trips[index]);
                                },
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 9.h),
        decoration: BoxDecoration(
          color:
              isSelected ? ZipoColors.primaryPurple : ZipoColors.surfaceCard,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : ZipoColors.textDark,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  final TripHistoryItem item;

  const _TripHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final completed = item.isCompleted;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: ZipoColors.surfaceLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: ZipoColors.borderLight,
          width: 1.15,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: completed
                  ? ZipoColors.focusedOtpFill
                  : const Color(0xFFFFE6E6),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.directions_car_outlined,
              color: completed ? ZipoColors.primaryPurple : ZipoColors.errorRed,
              size: 19.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.route,
                  style: TextStyle(
                    color: ZipoColors.textDark,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  item.meta,
                  style: TextStyle(
                    color: ZipoColors.textMuted,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  item.paymentMethod,
                  style: TextStyle(
                    color: ZipoColors.textMuted,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.amount,
                style: TextStyle(
                  color: ZipoColors.textDark,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                completed ? 'Completed' : 'Cancelled',
                style: TextStyle(
                  color: completed ? ZipoColors.emerald : ZipoColors.errorRed,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
