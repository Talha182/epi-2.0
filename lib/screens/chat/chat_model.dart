class ChatMessage {
  final String sender;
  final String text;
  final String time;
  final bool isMe;
  final String avatarUrl;
  String? reaction;
  final bool isVoiceMessage;
  final bool isTranscription;
  final String? audioPath;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
    required this.avatarUrl,
    this.reaction,
    this.isVoiceMessage = false,
    this.isTranscription = false,
    this.audioPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isMe': isMe,
      'sender': sender,
      'time': time,
      'avatarUrl': avatarUrl,
      'isVoiceMessage': isVoiceMessage,
      'isTranscription': isTranscription,
      'audioPath': audioPath,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'] ?? '',
      isMe: json['isMe'] ?? false,
      sender: json['sender'] ?? '',
      time: json['time'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      isVoiceMessage: json['isVoiceMessage'] ?? false,
      isTranscription: json['isTranscription'] ?? false,
      audioPath: json['audioPath'],
    );
  }
}