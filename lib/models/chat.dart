import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class Chat {
  final int id;
  final List<types.Message> messages;

  Chat({required this.id, required this.messages});

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      messages: (json['messages'] as List)
          .map((message) {
            try {
              return types.TextMessage.fromJson(message);
            } catch (e) {
              debugPrint('Error parsing message: $e, json: $message');
              return null;
            }
          })
          .where((message) => message != null)
          .cast<types.Message>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'messages': messages.map((message) => message.toJson()).toList(),
    };
  }
}