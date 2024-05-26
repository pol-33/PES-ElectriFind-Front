import 'dart:convert';
import 'package:electrifind/models/chat.dart';
import 'package:flutter/material.dart';
import 'base_service.dart';

class ChatService extends BaseService {
  Future<List<Chat>> fetchChats() async {
    final response = await super.get('/chats/all_chats/');

    if (response.statusCode == 200) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse) as Map<String, dynamic>;
      final chatsList = responseBody['chats'] as List<dynamic>;

      return chatsList.map((json) {
        try {
          return Chat.fromJson(json as Map<String, dynamic>);
        } catch (e) {
          debugPrint('Error parsing chat: $e, json: $json');
          return null;
        }
      }).where((chat) => chat != null).cast<Chat>().toList();
    } else {
      throw Exception('Error fetching chats: ${response.statusCode}');
    }
  }

  Future<Chat> createChat(String name) async {
    final response = await super.post('/chats/create_chat/', {'name': name}, headers: {});
    
    if (response.statusCode == 201) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse);
      return Chat.fromJson(responseBody);
    } else {
      throw Exception('Error creating chat: ${response.statusCode}');
    }
  }

  Future<void> updateChatName(int chatId, String newName) async {
    final response = await super.put('/chats/$chatId/update_chat_name/', {'name': newName});

    if (response.statusCode != 200) {
      throw Exception('Error updating chat name: ${response.statusCode}');
    }
  }


  Future<void> deleteChat(int chatId) async {
    final response = await super.delete('/chats/$chatId/delete_chat/');

    if (response.statusCode != 204) {
      throw Exception('Error deleting chat: ${response.statusCode}');
    }
  }

  Future<void> sendMessage(int chatId, String text, String authorType) async {
    final response = await super.post('/chats/$chatId/create_message/', {'text': text, 'author_type': authorType}, headers: {});
    
    if (response.statusCode != 201) {
      throw Exception('Error sending message: ${response.statusCode}');
    }
  }

  Future<String> getLLMResponse(int chatId, String text) async {
    final response = await super.post('/chats/get_llm_response/', {'chat_id': chatId.toString(), 'text': text}, headers: {});

    if (response.statusCode == 200) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse);
      return responseBody['response'] as String;
    } else {
      throw Exception('Error getting LLM response: ${response.statusCode}');
    }
  }
}
