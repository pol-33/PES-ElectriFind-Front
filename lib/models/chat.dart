import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class Chat {
  final String id;
  final List<types.Message> messages;

  Chat({required this.id, required this.messages});

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      messages: (json['messages'] as List).map((message) {
        return types.TextMessage.fromJson(message);
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'messages': messages.map((message) => message.toJson()).toList(),
    };
  }
}
