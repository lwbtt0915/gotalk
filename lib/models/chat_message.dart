class ChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime time;
  final bool showAvatar;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.showAvatar = true,
  });
}

final List<ChatMessage> sampleChatMessages = [
  ChatMessage(
    id: '1',
    text: 'hi',
    isMe: false,
    time: DateTime(2026, 7, 13, 9, 25),
  ),
  ChatMessage(
    id: '2',
    text: 'where are you from',
    isMe: true,
    time: DateTime(2026, 7, 13, 16, 30),
  ),
  ChatMessage(
    id: '3',
    text: 'Indonesia',
    isMe: false,
    time: DateTime(2026, 7, 13, 16, 31),
  ),
];
