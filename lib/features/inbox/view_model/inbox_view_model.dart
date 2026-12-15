import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/inbox/repo/inbox_repo.dart';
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
  final InboxRepo _repo = InboxRepo();
  final List<InboxNotificationItem> _messages = [];

  List<InboxNotificationItem> get messages => List.unmodifiable(_messages);

  Future<void> loadInbox() async {
    try {
      final rawList = await _repo.getInbox();
      _messages.clear();
      for (final item in rawList) {
        final id = (item['id'] ?? '').toString();
        final title = (item['title'] ?? 'Notification').toString();
        final body = (item['body'] ?? item['message'] ?? '').toString();
        final time = (item['created_at'] ?? item['time'] ?? '').toString();
        final isRead = item['is_read'] == true;
        _messages.add(
          InboxNotificationItem(
            id: id,
            title: title,
            body: body,
            time: time,
            icon: Icons.notifications_none_rounded,
            iconBgColor: ZipoColors.focusedOtpFill,
            iconColor: ZipoColors.primaryPurple,
            isUnread: !isRead,
          ),
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAsRead(String id) async {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index == -1 || !_messages[index].isUnread) return;
    _messages[index] = _messages[index].copyWith(isUnread: false);
    notifyListeners();

    if (id.isNotEmpty) {
      try {
        await _repo.markAsRead(id);
      } catch (_) {}
    }
  }
}
