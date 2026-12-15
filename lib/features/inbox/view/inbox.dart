import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/inbox/view_model/inbox_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class InboxScreen extends StatefulWidget {
  static const routeName = '/InboxScreen';

  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late final InboxViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = InboxViewModel()..loadInbox();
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
          backgroundColor: const Color(0xFFF7F7FB),
          body: SafeArea(
            child: Consumer<InboxViewModel>(
              builder: (context, vm, _) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      Text(
                        'Inbox',
                        style: TextStyle(
                          color: ZipoColors.textDark,
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Today',
                        style: TextStyle(
                          color: ZipoColors.textLabel,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Expanded(
                        child: vm.messages.isEmpty
                            ? Center(
                                child: Text(
                                  'No notifications yet',
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 24.h),
                                itemCount: vm.messages.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final item = vm.messages[index];
                                  return Material(
                                    color: ZipoColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(18.r),
                                    child: InkWell(
                                      onTap: () => vm.markAsRead(item.id),
                                      borderRadius: BorderRadius.circular(18.r),
                                      child: Padding(
                                        padding: EdgeInsets.all(14.w),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 44.w,
                                              height: 44.w,
                                              decoration: BoxDecoration(
                                                color: item.iconBgColor,
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(
                                                item.icon,
                                                color: item.iconColor,
                                                size: 20.sp,
                                              ),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          item.title,
                                                          style: TextStyle(
                                                            color: ZipoColors
                                                                .textDark,
                                                            fontSize: 14.5.sp,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                      if (item.isUnread)
                                                        Container(
                                                          width: 8.w,
                                                          height: 8.w,
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: ZipoColors
                                                                .primaryPurple,
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 3.h),
                                                  Text(
                                                    item.body,
                                                    style: TextStyle(
                                                      color:
                                                          ZipoColors.textLabel,
                                                      fontSize: 12.5.sp,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  Text(
                                                    item.time,
                                                    style: TextStyle(
                                                      color:
                                                          ZipoColors.textMuted,
                                                      fontSize: 11.5.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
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
