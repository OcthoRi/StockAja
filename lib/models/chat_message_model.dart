class ChatMessageModel {
  final String text;
  final bool fromBot;
  final DateTime createdAt;

  ChatMessageModel({
    required this.text,
    required this.fromBot,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}