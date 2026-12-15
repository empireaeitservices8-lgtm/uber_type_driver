import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/trip/repo/chat_with_rider_repo.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class ChatMessage {
  final String text;
  final bool isDriver;

  const ChatMessage({
    required this.text,
    required this.isDriver,
  });
}

class ChatWithRiderViewModel extends ViewModel {
  static const List<String> quickReplies = [
    "I'm here",
    'Stuck in traffic',
    'On my way',
  ];

  final ChatWithRiderRepo _repo = ChatWithRiderRepo();

  int? rideId;
  String riderName = 'Rider';
  String riderInitial = 'R';
  String pickupLabel = 'Pickup';
  final TextEditingController messageController = TextEditingController();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoadingMessages => _isLoading;

  Future<void> init({
    int? rideId,
    String? riderName,
    String? pickupLabel,
  }) async {
    this.rideId = rideId;
    if (riderName != null && riderName.trim().isNotEmpty) {
      this.riderName = riderName.trim();
      riderInitial = this.riderName[0].toUpperCase();
    }
    if (pickupLabel != null && pickupLabel.trim().isNotEmpty) {
      this.pickupLabel = 'Pickup · ${pickupLabel.trim()}';
    }
    notifyListeners();
    await loadMessages();
  }

  Future<void> loadMessages() async {
    if (rideId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final rawList = await _repo.loadMessages(rideId!);
      _messages.clear();
      for (final item in rawList) {
        final text = (item['message'] ?? item['text'] ?? '').toString().trim();
        if (text.isEmpty) continue;
        final sender =
            (item['sender'] ?? item['sender_type'] ?? '').toString().toLowerCase();
        final isDriver = item['is_driver'] == true || sender == 'driver';
        _messages.add(ChatMessage(text: text, isDriver: isDriver));
      }
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage([String? customText]) async {
    final text = (customText ?? messageController.text).trim();
    if (text.isEmpty) return;

    if (customText == null) {
      messageController.clear();
    }
    _messages.add(ChatMessage(text: text, isDriver: true));
    notifyListeners();

    if (rideId != null) {
      try {
        await _repo.sendMessage(rideId!, message: text);
      } catch (e) {
        debugPrint(WebAPIService.extractErrorMessage(e));
      }
    }
  }

  void callRider(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling $riderName...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
