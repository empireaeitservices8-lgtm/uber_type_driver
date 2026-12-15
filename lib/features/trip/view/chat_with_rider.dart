import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:uber_type_driver/features/trip/view_model/chat_with_rider_view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class ChatWithRiderScreen extends StatefulWidget {
  static const routeName = '/ChatWithRiderScreen';

  const ChatWithRiderScreen({super.key});

  @override
  State<ChatWithRiderScreen> createState() => _ChatWithRiderScreenState();
}

class _ChatWithRiderScreenState extends State<ChatWithRiderScreen> {
  late final ChatWithRiderViewModel _viewModel;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _viewModel = ChatWithRiderViewModel();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _viewModel.init(
          rideId: args['rideId'] != null
              ? int.tryParse(args['rideId'].toString())
              : null,
          riderName: args['riderName']?.toString(),
          pickupLabel: args['pickupLabel']?.toString(),
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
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
            child: Consumer<ChatWithRiderViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    // Header bar
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
                      child: Row(
                        children: [
                          const ZipoBackButton(),
                          SizedBox(width: 12.w),
                          Container(
                            width: 38.w,
                            height: 38.w,
                            decoration: const BoxDecoration(
                              color: ZipoColors.primaryPurple,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              vm.riderInitial,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vm.riderName,
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  vm.pickupLabel,
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: ZipoColors.focusedOtpFill,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => vm.callRider(context),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 40.w,
                                height: 40.w,
                                child: Icon(
                                  Icons.call_outlined,
                                  color: ZipoColors.primaryPurple,
                                  size: 20.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      color: ZipoColors.borderLight,
                      height: 1,
                    ),

                    // Messages list
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 16.h,
                        ),
                        itemCount: vm.messages.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 18.h),
                              child: Center(
                                child: Text(
                                  'Today 8:32 AM',
                                  style: TextStyle(
                                    color: ZipoColors.textMuted,
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }
                          final message = vm.messages[index - 1];
                          return Align(
                            alignment: message.isDriver
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: EdgeInsets.only(bottom: 12.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                              constraints: BoxConstraints(maxWidth: 260.w),
                              decoration: BoxDecoration(
                                color: message.isDriver
                                    ? ZipoColors.primaryPurple
                                    : ZipoColors.surfaceInput,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(18.r),
                                  topRight: Radius.circular(18.r),
                                  bottomLeft: Radius.circular(
                                    message.isDriver ? 18.r : 6.r,
                                  ),
                                  bottomRight: Radius.circular(
                                    message.isDriver ? 6.r : 18.r,
                                  ),
                                ),
                              ),
                              child: Text(
                                message.text,
                                style: TextStyle(
                                  color: message.isDriver
                                      ? Colors.white
                                      : ZipoColors.textDark,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Quick replies + message composer
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ChatWithRiderViewModel.quickReplies
                                  .map(
                                    (reply) => Padding(
                                      padding: EdgeInsets.only(right: 8.w),
                                      child: GestureDetector(
                                        onTap: () {
                                          vm.sendMessage(reply);
                                          _scrollToBottom();
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                            vertical: 9.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: ZipoColors.surfaceCard,
                                            borderRadius:
                                                BorderRadius.circular(20.r),
                                          ),
                                          child: Text(
                                            reply,
                                            style: TextStyle(
                                              color: ZipoColors.textDark,
                                              fontSize: 12.5.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: vm.messageController,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) {
                                    vm.sendMessage();
                                    _scrollToBottom();
                                  },
                                  cursorColor: ZipoColors.primaryPurple,
                                  style: TextStyle(
                                    color: ZipoColors.textDark,
                                    fontSize: 14.sp,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Message Alex...',
                                    hintStyle: TextStyle(
                                      color: ZipoColors.textMuted
                                          .withValues(alpha: 0.75),
                                      fontSize: 14.sp,
                                    ),
                                    filled: true,
                                    fillColor: ZipoColors.surfaceInput,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 18.w,
                                      vertical: 13.h,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(26.r),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Material(
                                color: ZipoColors.primaryPurple,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: () {
                                    vm.sendMessage();
                                    _scrollToBottom();
                                  },
                                  customBorder: const CircleBorder(),
                                  child: SizedBox(
                                    width: 46.w,
                                    height: 46.w,
                                    child: Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
