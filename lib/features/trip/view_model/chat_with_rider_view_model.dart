import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';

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

  final String riderName = 'Alex M.';
  final String riderInitial = 'A';
  final String pickupLabel = 'Pickup · Central Mall';
  final TextEditingController messageController = TextEditingController();

  final List<ChatMessage> _messages = [
    const ChatMessage(
      text: 'I am at Gate 2 near the ATM',
      isDriver: false,
    ),
    const ChatMessage(
      text: 'Reached. White Camry',
      isDriver: true,
    ),
    const ChatMessage(
      text: 'Ok, I can see you',
      isDriver: false,
    ),
    const ChatMessage(
      text: 'Waiting at the gate',
      isDriver: true,
    ),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void sendMessage([String? customText]) {
    final text = (customText ?? messageController.text).trim();
    if (text.isEmpty) return;

    _messages.add(ChatMessage(text: text, isDriver: true));
    if (customText == null) {
      messageController.clear();
    }
    notifyListeners();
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
