import 'dart:convert';
import 'package:electrifind/models/chat.dart';
import 'package:flutter/material.dart';
import 'base_service.dart';

class ChatService extends BaseService {
  Future<List<Chat>> fetchChats() async {
    final response = await super.get('/chats/all_chats/');
    debugPrint(response.body);

    if (response.statusCode == 200) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      debugPrint(decodedResponse);
      final responseBody = jsonDecode(decodedResponse) as Map<String, dynamic>;
      final chatsList = responseBody['chats'] as List<dynamic>;
      debugPrint(chatsList.toString());

      return chatsList.map((json) {
        try {
          return Chat.fromJson(json as Map<String, dynamic>);
        } catch (e) {
          debugPrint('Error parsing chat: $e');
          return null;
        }
      }).where((chat) => chat != null).cast<Chat>().toList();
    } else {
      throw Exception('Error fetching chats: ${response.statusCode}');
    }
  }

  Future<Chat> createChat() async {
    final response = await super.post('/chats/create_chat/', {});
    
    if (response.statusCode == 201) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse);
      return Chat.fromJson(responseBody);
    } else {
      throw Exception('Error creating chat: ${response.statusCode}');
    }
  }

  Future<void> sendMessage(int chatId, String text, String authorType) async {
    final response = await super.post('/chats/$chatId/create_message/', {'text': text, 'author_type': authorType});
    
    if (response.statusCode != 201) {
      throw Exception('Error sending message: ${response.statusCode}');
    }
  }
}
