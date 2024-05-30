import 'package:flutter/material.dart';
import 'package:electrifind/screens/help_chat_screen.dart';
import 'package:electrifind/services/chat_service.dart';
import 'package:electrifind/models/chat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:uuid/uuid.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
    _sortChatsDescending();
    setState(() {});
  }

  void _createNewChat() async {
    final newChat = await _chatService.createChat('New Chat');

    // Send a welcome message
    final firstMessage = types.TextMessage(
      author: const types.User(id: 'bot-id'),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: AppLocalizations.of(context)?.welcomeMessage ?? 'Hola! Em dic Trini. Com puc ajudar-te avui?',
    );
    newChat.messages.insert(0, firstMessage);
    await _chatService.sendMessage(newChat.id, firstMessage.text, 'bot');
    
    setState(() {
      _chats.insert(0, newChat); // Insert new chat at the beginning
    });
    _navigateToChatScreen(newChat);
  }

  void _deleteChat(Chat chat) async {
    await _chatService.deleteChat(chat.id);
    setState(() {
      _chats.remove(chat);
    });
  }

  void _navigateToChatScreen(Chat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HelpChatScreen(chat: chat),
      ),
    ).then((_) {
      // Re-sort the chats list and update the state when returning from HelpChatScreen
      _sortChatsDescending();
      setState(() {});
    });
  }

  void _sortChatsDescending() {
    _chats.sort((a, b) {
      if (a.messages.isEmpty && b.messages.isEmpty) {
        return b.createdAt.compareTo(a.createdAt);
      } else if (a.messages.isEmpty) {
        return b.messages.elementAt(0).createdAt!.compareTo(a.createdAt);
      } else if (b.messages.isEmpty) {
        return b.createdAt.compareTo(a.messages.elementAt(0).createdAt!);
      } else {
        return b.messages.elementAt(0).createdAt!.compareTo(a.messages.elementAt(0).createdAt!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.assistanceChats ?? "Xats d'Assistència"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createNewChat,
                child: Text(AppLocalizations.of(context)?.createNewChat ?? "Crear Nou Xat"),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _chats.length,
              itemBuilder: (context, index) {
                final chat = _chats[index];
                return ListTile(
                  title: Text(chat.name),
                  subtitle: Text(
                    chat.messages.isNotEmpty
                        ? ((chat.messages.first as types.TextMessage).text.length > 50 
                            ? '${(chat.messages.first as types.TextMessage).text.substring(0, 50)}...' 
                            : (chat.messages.first as types.TextMessage).text)
                        : (AppLocalizations.of(context)?.noMessagesYet ?? "Encara no hi ha missatges"),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteChat(chat),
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
