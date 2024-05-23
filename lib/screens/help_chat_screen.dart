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
  final types.User _bot = const types.User(id: 'bot-id');
  final ChatService _chatService = ChatService();
  bool _isFirstMessage = false;  // Flag to track the first message

  @override
  void initState() {
    super.initState();
    _isFirstMessage = widget.chat.messages.length < 2;
  }

  void _sendMessage(types.PartialText message) async {
    final textMessage = types.TextMessage(
      author: _user,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: message.text,
    );

    setState(() {
      widget.chat.messages.insert(0, textMessage);
    });

    // Insert a typing indicator message
    final typingMessage = types.TextMessage(
      author: _bot,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: '...',
    );

    setState(() {
      widget.chat.messages.insert(0, typingMessage);
    });

    if (_isFirstMessage) {
      _isFirstMessage = false;  // Set the flag to false after the first message
      String newChatName = await _chatService.getLLMResponse( -1,
                                  "Express this message in less than 5 words. "
                                  "Your answer can't be longer than 5 words in any circumstance. "
                                  "Message:${message.text}"
                                );
      newChatName = newChatName.replaceAll('"', '');
      newChatName = newChatName.split('\n').first;
      newChatName = newChatName.split(' ').take(6).join(' ');
      setState(() {
        widget.chat.name = newChatName;
      });
      await _chatService.updateChatName(widget.chat.id, newChatName);
    }

    await _chatService.sendMessage(widget.chat.id, message.text, 'user');
    String responseIA = await _chatService.getLLMResponse(widget.chat.id, message.text);
    await _chatService.sendMessage(widget.chat.id, responseIA, 'bot');

    final responseMessageIA = types.TextMessage(
      author: _bot,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: responseIA,
    );

    setState(() {
      // Remove typing indicator message and insert the response message
      widget.chat.messages.remove(typingMessage);
      widget.chat.messages.insert(0, responseMessageIA);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat.name),
      ),
      body: chat_ui.Chat(
        messages: widget.chat.messages,
        onSendPressed: _sendMessage,
        user: _user,
      ),
    );
  }
}
