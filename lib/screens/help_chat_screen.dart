import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart' as chat_ui;
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:uuid/uuid.dart';
import 'package:electrifind/models/chat.dart' as custom_chat;
import 'package:electrifind/services/chat_service.dart';

class HelpChatScreen extends StatefulWidget {
  final custom_chat.Chat chat;

  const HelpChatScreen({required this.chat, super.key});

  @override
  HelpChatScreenState createState() => HelpChatScreenState();
}

class HelpChatScreenState extends State<HelpChatScreen> {
  final types.User _user = const types.User(id: 'user-id');
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xat d\'ajuda'),
      ),
      body: chat_ui.Chat(
        messages: widget.chat.messages,
        onSendPressed: (types.PartialText message) async {
          final textMessage = types.TextMessage(
            author: _user,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            id: const Uuid().v4(),
            text: message.text,
          );

          setState(() {
            widget.chat.messages.insert(0, textMessage);
          });

          await _chatService.sendMessage(widget.chat, message.text);
          setState(() {});
        },
        user: _user,
      ),
    );
  }
}
