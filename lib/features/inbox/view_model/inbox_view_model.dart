import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class InboxNotificationItem {
  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final bool isUnread;

  const InboxNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    this.isUnread = false,
  });

  InboxNotificationItem copyWith({bool? isUnread}) {
    return InboxNotificationItem(
      id: id,
      title: title,
      body: body,
      time: time,
      icon: icon,
      iconBgColor: iconBgColor,
      iconColor: iconColor,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

class InboxViewModel extends ViewModel {
  final List<InboxNotificationItem> _messages = [
    const InboxNotificationItem(
      id: 'payout',
      title: 'Payout sent',
      body: '₹7,980 is on its way to your bank',
      time: '8:59 AM',
      icon: Icons.account_balance_wallet_outlined,
      iconBgColor: ZipoColors.emeraldSoft,
      iconColor: ZipoColors.emerald,
      isUnread: true,
    ),
    const InboxNotificationItem(
      id: 'surge',
      title: 'Surge near City Mall',
      body: 'Demand is 1.4x for the next 30 min',
      time: '8:10 AM',
      icon: Icons.bolt_rounded,
      iconBgColor: Color(0xFFFFF2D6),
      iconColor: ZipoColors.driverBadgeAmber,
      isUnread: true,
    ),
    const InboxNotificationItem(
      id: 'insurance',
      title: 'Insurance expires soon',
      body: 'Upload a new copy by 12 Dec',
      time: 'Yesterday',
      icon: Icons.description_outlined,
      iconBgColor: Color(0xFFFFE6E6),
      iconColor: ZipoColors.errorRed,
    ),
    const InboxNotificationItem(
      id: 'refer',
      title: 'Refer a driver',
      body: 'Earn ₹1,000 for every driver',
      time: 'Yesterday',
      icon: Icons.card_giftcard_outlined,
      iconBgColor: ZipoColors.focusedOtpFill,
      iconColor: ZipoColors.primaryPurple,
    ),
    const InboxNotificationItem(
      id: 'safety',
      title: 'Safety tip',
      body: 'Verify the rider PIN before starting',
      time: '25 Nov',
      icon: Icons.verified_user_outlined,
      iconBgColor: ZipoColors.surfaceCard,
      iconColor: ZipoColors.textLabel,
    ),
  ];

  List<InboxNotificationItem> get messages => List.unmodifiable(_messages);

  void markAsRead(String id) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index == -1 || !_messages[index].isUnread) return;
    _messages[index] = _messages[index].copyWith(isUnread: false);
    notifyListeners();
  }
}
