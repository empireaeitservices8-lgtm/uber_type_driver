import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/account/view_model/help_center_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class HelpCenterScreen extends StatefulWidget {
  static const routeName = '/HelpCenterScreen';

  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  late final HelpCenterViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HelpCenterViewModel()..loadHelpTopics();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openSupportChatSheet() {
    _viewModel.loadChatHistory();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ZipoColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder: (sheetContext) {
        return ChangeNotifierProvider.value(
          value: _viewModel,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: SizedBox(
              height: 480.h,
              child: Consumer<HelpCenterViewModel>(
                builder: (context, vm, _) {
                  return Column(
                    children: [
                      SizedBox(height: 12.h),
                      Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: ZipoColors.borderLight,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 14.h,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'XLIV GO Support Chat',
                              style: TextStyle(
                                color: ZipoColors.textDark,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: ZipoColors.borderLight),
                      Expanded(
                        child: vm.isLoadingChat
                            ? const Center(child: CircularProgressIndicator())
                            : vm.messages.isEmpty
                                ? Center(
                                    child: Text(
                                      vm.chatError ??
                                          'Start a conversation with XLIV GO Support',
                                      style: TextStyle(
                                        color: ZipoColors.textMuted,
                                        fontSize: 13.5.sp,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    padding: EdgeInsets.all(16.w),
                                    itemCount: vm.messages.length,
                                    itemBuilder: (context, index) {
                                      final msg = vm.messages[index];
                                      return Align(
                                        alignment: msg.isDriver
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          margin: EdgeInsets.only(bottom: 10.h),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                            vertical: 10.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: msg.isDriver
                                                ? ZipoColors.primaryPurple
                                                : ZipoColors.surfaceCard,
                                            borderRadius:
                                                BorderRadius.circular(14.r),
                                          ),
                                          child: Text(
                                            msg.message,
                                            style: TextStyle(
                                              color: msg.isDriver
                                                  ? Colors.white
                                                  : ZipoColors.textDark,
                                              fontSize: 13.5.sp,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ),
                      if (vm.chatError != null && vm.messages.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 4.h,
                          ),
                          child: Text(
                            vm.chatError!,
                            style: TextStyle(
                              color: ZipoColors.errorRed,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: vm.messageController,
                                decoration: InputDecoration(
                                  hintText: 'Type your message...',
                                  filled: true,
                                  fillColor: ZipoColors.surfaceCard,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 12.h,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                onSubmitted: (_) => vm.sendMessage(),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            IconButton(
                              onPressed: vm.isSendingMessage
                                  ? null
                                  : vm.sendMessage,
                              style: IconButton.styleFrom(
                                backgroundColor: ZipoColors.primaryPurple,
                                foregroundColor: Colors.white,
                              ),
                              icon: vm.isSendingMessage
                                  ? SizedBox(
                                      width: 18.w,
                                      height: 18.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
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
            child: Consumer<HelpCenterViewModel>(
              builder: (context, vm, _) {
                final topics = vm.filteredTopics;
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
                                      'Help',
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
                              TextField(
                                controller: vm.searchController,
                                onChanged: vm.onSearchChanged,
                                cursorColor: ZipoColors.primaryPurple,
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 14.5.sp,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search for help',
                                  hintStyle: TextStyle(
                                    color: ZipoColors.textMuted
                                        .withValues(alpha: 0.75),
                                    fontSize: 14.sp,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: ZipoColors.primaryPurple,
                                    size: 20.sp,
                                  ),
                                  filled: true,
                                  fillColor: ZipoColors.surfaceCard,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 14.h,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 22.h),
                              Text(
                                'Popular topics',
                                style: TextStyle(
                                  color: ZipoColors.textDark,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              ...List.generate(topics.length, (index) {
                                final topic = topics[index];
                                final isLast = index == topics.length - 1;
                                return Column(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (topic.opensSafetyToolkit) {
                                          vm.onTopicTap(context, topic);
                                        } else {
                                          _openSupportChatSheet();
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(14.r),
                                      child: Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 12.h),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: const BoxDecoration(
                                                color: ZipoColors.focusedOtpFill,
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(
                                                topic.icon,
                                                color: ZipoColors.primaryPurple,
                                                size: 19.sp,
                                              ),
                                            ),
                                            SizedBox(width: 14.w),
                                            Expanded(
                                              child: Text(
                                                topic.title,
                                                style: TextStyle(
                                                  color: ZipoColors.textDark,
                                                  fontSize: 14.5.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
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
                                        padding: EdgeInsets.only(left: 54.w),
                                        child: const Divider(
                                          color: ZipoColors.borderLight,
                                          height: 1,
                                        ),
                                      ),
                                  ],
                                );
                              }),
                              SizedBox(height: 20.h),

                              // Support chat banner
                              InkWell(
                                onTap: _openSupportChatSheet,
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
                                        Icons.receipt_long_outlined,
                                        color: ZipoColors.primaryPurple,
                                        size: 22.sp,
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Need help with a trip?',
                                              style: TextStyle(
                                                color: ZipoColors.textDark,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              'Chat with XLIV GO Support',
                                              style: TextStyle(
                                                color: ZipoColors.textLabel,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: ZipoColors.primaryPurple,
                                        size: 20.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                        child: SizedBox(
                          width: double.infinity,
                          height: 54.h,
                          child: ElevatedButton.icon(
                            onPressed: _openSupportChatSheet,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ZipoColors.primaryPurple,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            icon: Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 19.sp,
                            ),
                            label: Text(
                              'Contact support',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                              ),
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
