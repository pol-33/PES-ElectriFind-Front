import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:electrifind/models/chat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class ChatService {
  final String _baseUrl = 'http://10.0.2.2:8080/api'; // Adjust the URL accordingly

  List<Chat> _chats = [];
  List<Chat> get chats => _chats;

  Future<void> fetchChats() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/chats/'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> responseBody = json.decode(response.body);
      _chats = responseBody.map((json) => Chat.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load chats');
    }
  }

  Future<Chat> createChat() async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chats/create_chat/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'id': const Uuid().v4(), 'messages': []}),
    );

    if (response.statusCode == 201) {
      final chat = Chat.fromJson(json.decode(response.body));
      _chats.add(chat);
      return chat;
    } else {
      throw Exception('Failed to create chat');
    }
  }

  Future<void> sendMessage(Chat chat, String messageText) async {
    final textMessage = types.TextMessage(
      author: const types.User(id: 'user-id'),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: messageText,
    );

    chat.messages.insert(0, textMessage);

    final response = await http.post(
      Uri.parse('$_baseUrl/chats/${chat.id}/messages/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(textMessage.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to send message');
    }
  }
}
