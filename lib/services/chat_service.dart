import 'dart:convert';
import 'package:electrifind/models/chat.dart';
import 'base_service.dart';

class ChatService extends BaseService {
  Future<List<Chat>> fetchChats() async {
    final response = await super.get('/chats/');
    
    if (response.statusCode == 200) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse) as List;
      return responseBody.map((json) => Chat.fromJson(json)).toList();
    } else {
      throw Exception('Error fetching chats: ${response.statusCode}');
    }
  }

  Future<Chat> createChat() async {
    final response = await super.post('/chats/', {});
    
    if (response.statusCode == 201) {
      final decodedResponse = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(decodedResponse);
      return Chat.fromJson(responseBody);
    } else {
      throw Exception('Error creating chat: ${response.statusCode}');
    }
  }

  Future<void> sendMessage(int chatId, String text) async {
    final response = await super.post('/chats/$chatId/messages/', {'text': text});
    
    if (response.statusCode != 201) {
      throw Exception('Error sending message: ${response.statusCode}');
    }
  }
}
