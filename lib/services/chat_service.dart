import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:electrifind/models/chat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class ChatService {
  final String _baseUrl = 'http://10.0.2.2:11434/api/generate';
  //final String _baseUrl = 'http://nattech.fib.upc.edu:11434/api/generate';

  final List<Chat> _chats = [];
  List<Chat> get chats => _chats;

  Future<Chat> createChat() async {
    final newChat = Chat(id: const Uuid().v4(), messages: []);
    _chats.add(newChat);
    return newChat;
  }

  Future<Chat?> getChatById(String id) async {
    return _chats.firstWhere((chat) => chat.id == id);
  }

  Future<void> sendMessage(Chat chat, String messageText) async {
    final response = await http.post(
      Uri.parse(_baseUrl), // Adjust the URL
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': 'llama3',
        'prompt': messageText,
        'stream': false,
      }),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final String replyText = responseData['response'];

      final botMessage = types.TextMessage(
        author: const types.User(id: 'bot-id'),
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: const Uuid().v4(),
        text: replyText,
      );

      chat.messages.insert(0, botMessage);
    } else {
      throw Exception('Failed to connect to Ollama API: ${response.statusCode}');
    }
  }
}
