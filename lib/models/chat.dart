import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class Chat {
  final int id;
  String name = 'New Chat';
  final int createdAt;
  final List<types.Message> messages;

  Chat({required this.id, required this.name, required this.createdAt, required this.messages});

  factory Chat.fromJson(Map<String, dynamic> json) {
    List<types.Message> messages = (json['messages'] as List)
        .map((message) {
          try {
            return types.TextMessage.fromJson(transformMessageKeys(message));
          } catch (e) {
            debugPrint('Error parsing message: $e, json: $message');
            return null;
          }
        })
        .where((message) => message != null)
        .cast<types.Message>()
        .toList();

    // Sort messages by createdAt
    messages.sort((a, b) {
      return b.createdAt!.compareTo(a.createdAt!);
    });

    return Chat(
      id: json['id'],
      //name: json['name'],
      name: 'New Chat',
      createdAt: DateTime.parse(json['created_at']).millisecondsSinceEpoch,
      messages: messages,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt,
      'messages': messages.map((message) => message.toJson()).toList(),
    };
  }

  static Map<String, dynamic> transformMessageKeys(Map<String, dynamic> message) {
    return {
      'author': {'id': '${message['author_type']}-id'},
      'createdAt': DateTime.parse(message['created_at']).millisecondsSinceEpoch,
      'id': message['id'].toString(),
      'text': message['text'],
    };
  }
}