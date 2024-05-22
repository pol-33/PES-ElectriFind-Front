import 'package:flutter/material.dart';
import 'package:electrifind/screens/help_chat_screen.dart';
import 'package:electrifind/services/chat_service.dart';
import 'package:electrifind/models/chat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  ChatsListScreenState createState() => ChatsListScreenState();
}

class ChatsListScreenState extends State<ChatsListScreen> {
  final ChatService _chatService = ChatService();
  List<Chat> _chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  void _loadChats() async {
    _chats = await _chatService.fetchChats();
    setState(() {});
  }

  void _createNewChat() async {
    final newChat = await _chatService.createChat();
    setState(() {
      _chats.add(newChat);
    });
    _navigateToChatScreen(newChat);
  }

  void _navigateToChatScreen(Chat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HelpChatScreen(chat: chat),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createNewChat,
                child: const Text('Create New Chat'),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _chats.length,
              itemBuilder: (context, index) {
                final chat = _chats[index];
                return ListTile(
                  title: Text('Chat ${index + 1}'),
                  subtitle: Text(
                    chat.messages.isNotEmpty
                      ? ((chat.messages.first as types.TextMessage).text.length > 50 
                        ? '${(chat.messages.first as types.TextMessage).text.substring(0, 50)}...' 
                        : (chat.messages.first as types.TextMessage).text)
                      : 'No messages yet',
                  ),
                  onTap: () => _navigateToChatScreen(chat),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
