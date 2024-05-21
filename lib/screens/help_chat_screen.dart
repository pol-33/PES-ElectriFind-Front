import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HelpChatScreen extends StatefulWidget {
  const HelpChatScreen({super.key});

  @override
  HelpChatScreenState createState() => HelpChatScreenState();
}

class HelpChatScreenState extends State<HelpChatScreen> {
  List<types.Message> _messages = [];
  final types.User _user = const types.User(id: 'user-id');
  final String _ollamaUrl = 'http://10.0.2.2:11434/api/generate'; // Updated to local Ollama API endpoint

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
  }

  void _loadInitialMessages() {
    final textMessage = types.TextMessage(
      author: const types.User(id: 'bot-id'),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: 'Hello! My name is Trini. How can I help you today?',
    );

    setState(() {
      _messages = [textMessage];
    });
  }

  Future<void> _sendMessageToLLM(String text) async {
    final response = await http.post(
      Uri.parse(_ollamaUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': 'llama3', // Specify the model you are using
        'prompt': text,
        'stream': false, // Set to false to get a single JSON response
      }),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final String replyText = responseData['response']; // Adjust based on the actual response structure

      final botMessage = types.TextMessage(
        author: const types.User(id: 'bot-id'),
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: const Uuid().v4(),
        text: replyText,
      );

      setState(() {
        _messages.insert(0, botMessage);
      });
    } else {
      // Handle error response
      debugPrint('Failed to connect to Ollama API${response.statusCode}${response.body}');
    }
  }

  void _handleSendPressed(types.PartialText message) {
    final textMessage = types.TextMessage(
      author: _user,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: const Uuid().v4(),
      text: message.text,
    );

    setState(() {
      _messages.insert(0, textMessage);
    });

    // Send the message to LLM
    _sendMessageToLLM(message.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xat d\'ajuda'),
      ),
      body: Chat(
        messages: _messages,
        onSendPressed: _handleSendPressed,
        user: _user,
      ),
    );
  }
}