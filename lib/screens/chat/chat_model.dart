class ChatMessage {
  final String sender;
  final String text;
  final String time;
  final bool isMe;
  final String avatarUrl;
  String? reaction;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
    required this.avatarUrl,
    this.reaction,
  });
}
