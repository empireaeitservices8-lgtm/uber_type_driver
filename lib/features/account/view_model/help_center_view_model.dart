import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/repo/help_center_repo.dart';
import 'package:uber_type_driver/features/account/view/safety_toolkit.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class HelpTopicItem {
  final String title;
  final IconData icon;
  final bool opensSafetyToolkit;

  const HelpTopicItem({
    required this.title,
    required this.icon,
    this.opensSafetyToolkit = false,
  });
}

class SupportChatMessage {
  final String message;
  final bool isDriver;
  final String timestamp;

  const SupportChatMessage({
    required this.message,
    required this.isDriver,
    this.timestamp = '',
  });
}

class HelpCenterViewModel extends ViewModel {
  final List<HelpTopicItem> _allTopics = [
    const HelpTopicItem(
      title: 'Earnings & payouts',
      icon: Icons.account_balance_wallet_outlined,
    ),
    const HelpTopicItem(
      title: 'Trips & ratings',
      icon: Icons.directions_car_outlined,
    ),
    const HelpTopicItem(
      title: 'Documents & vehicle',
      icon: Icons.description_outlined,
    ),
    const HelpTopicItem(
      title: 'Safety & incidents',
      icon: Icons.verified_user_outlined,
      opensSafetyToolkit: true,
    ),
    const HelpTopicItem(
      title: 'Account & profile',
      icon: Icons.person_outline_rounded,
    ),
  ];

  final HelpCenterRepo _repo = HelpCenterRepo();

  final TextEditingController searchController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  String _query = '';
  bool _isLoadingChat = false;
  bool _isSendingMessage = false;
  String? _chatError;
  final List<SupportChatMessage> _messages = [];

  List<HelpTopicItem> get filteredTopics {
    if (_query.trim().isEmpty) return List.unmodifiable(_allTopics);
    final lower = _query.trim().toLowerCase();
    return _allTopics
        .where((t) => t.title.toLowerCase().contains(lower))
        .toList();
  }

  bool get isLoadingChat => _isLoadingChat;
  bool get isSendingMessage => _isSendingMessage;
  String? get chatError => _chatError;
  List<SupportChatMessage> get messages => List.unmodifiable(_messages);

  Future<void> loadHelpTopics() async {
    try {
      final data = await _repo.getHelpTopics();
      final rawTopics = data['topics'] ?? data['categories'] ?? data['results'];
      if (rawTopics is List && rawTopics.isNotEmpty) {
        _allTopics.clear();
        for (final item in rawTopics) {
          final title = item is Map
              ? (item['title'] ?? item['name'] ?? '').toString()
              : item.toString();
          if (title.trim().isEmpty) continue;
          _allTopics.add(
            HelpTopicItem(
              title: title,
              icon: Icons.help_outline_rounded,
              opensSafetyToolkit: title.toLowerCase().contains('safety'),
            ),
          );
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> createSupportTicket(
    BuildContext context, {
    int? rideId,
    required String subject,
    required String message,
  }) async {
    try {
      await _repo.createSupportTicket(
        rideId: rideId,
        subject: subject,
        message: message,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Support ticket submitted successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void onSearchChanged(String value) {
    _query = value;
    notifyListeners();
  }

  void onTopicTap(BuildContext context, HelpTopicItem topic) {
    if (topic.opensSafetyToolkit) {
      Navigator.pushNamed(context, SafetyToolkitScreen.routeName);
      return;
    }
    loadChatHistory();
  }

  Future<void> loadChatHistory() async {
    _isLoadingChat = true;
    _chatError = null;
    notifyListeners();

    try {
      final rawList = await _repo.getSupportChatHistory();
      _messages.clear();
      for (final item in rawList) {
        final text = (item['message'] ?? item['text'] ?? '').toString();
        if (text.trim().isEmpty) continue;
        final sender = (item['sender'] ?? item['sender_type'] ?? '')
            .toString()
            .toLowerCase();
        final isDriver = item['is_from_user'] == true ||
            item['is_driver'] == true ||
            sender == 'user' ||
            sender == 'driver';
        final time = (item['created_at'] ?? item['timestamp'] ?? '').toString();
        _messages.add(
          SupportChatMessage(
            message: text,
            isDriver: isDriver,
            timestamp: time,
          ),
        );
      }
    } catch (e) {
      _chatError = WebAPIService.extractErrorMessage(e);
    }

    _isLoadingChat = false;
    notifyListeners();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || _isSendingMessage) return;

    _isSendingMessage = true;
    _chatError = null;
    notifyListeners();

    try {
      final response = await _repo.sendSupportMessage(message: text);
      messageController.clear();
      _messages.add(
        SupportChatMessage(
          message: response['message']?.toString() ?? text,
          isDriver: true,
          timestamp: response['created_at']?.toString() ?? '',
        ),
      );
      if (response['reply'] != null &&
          response['reply'].toString().trim().isNotEmpty) {
        _messages.add(
          SupportChatMessage(
            message: response['reply'].toString(),
            isDriver: false,
          ),
        );
      }
    } catch (e) {
      _chatError = WebAPIService.extractErrorMessage(e);
    }

    _isSendingMessage = false;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    messageController.dispose();
    super.dispose();
  }
}
