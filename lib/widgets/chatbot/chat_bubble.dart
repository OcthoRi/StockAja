import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/chat_message_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessageModel message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fromBot = message.fromBot;
    final maxWidth = math.min(MediaQuery.of(context).size.width * 0.78, 520.0);

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: fromBot ? scheme.surfaceContainerHigh : scheme.primary,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(fromBot ? 4 : 16),
          bottomRight: Radius.circular(fromBot ? 16 : 4),
        ),
      ),
      child: Text(
        message.text,
        style: TextStyle(
          color: fromBot ? scheme.onSurface : Colors.white,
          height: 1.4,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: fromBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (fromBot) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: scheme.primary,
              child: const Icon(Icons.smart_toy, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  fromBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                bubble,
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    DateFormatter.time(message.createdAt),
                    style: TextStyle(fontSize: 10, color: scheme.outline),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}