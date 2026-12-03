import 'package:flutter/material.dart';

import '../../screens/chatbot/chatbot_screen.dart';

class ChatbotButton extends StatelessWidget {
  const ChatbotButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: 'Asisten StockAja',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ChatbotScreen()),
      ),
      icon: const Icon(Icons.smart_toy_outlined),
    );
  }
}