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

/// 默认聊天消息（用于未匹配到具体会话时）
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

/// 按 MessageItem.id 映射到对应会话的消息列表
/// 这样可以给不同的联系人展示不同的聊天记录
final Map<String, List<ChatMessage>> chatMessagesByContact = {
  'user1': [
    ChatMessage(
      id: 'lf1',
      text: 'hello',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 15),
    ),
    ChatMessage(
      id: 'lf2',
      text: 'Hi! Nice to meet you 😊',
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 16),
    ),
    ChatMessage(
      id: 'lf3',
      text: 'Where are you from?',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 18),
    ),
    ChatMessage(
      id: 'lf4',
      text: "I'm from China 🇨🇳",
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 19),
    ),
    ChatMessage(
      id: 'lf5',
      text: 'Cool! I love Chinese culture ❤️',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 22),
    ),
    ChatMessage(
      id: 'lf6',
      text: 'Thank you! Would you like to practice Chinese together?',
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 25),
    ),
    ChatMessage(
      id: 'lf7',
      text: 'Yes, that would be great! 🎉',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 28),
    ),
    ChatMessage(
      id: 'lf8',
      text: "Let's start with basic greetings. 你好！",
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 30),
    ),
    ChatMessage(
      id: 'lf9',
      text: '你好！ Nǐ hǎo! 😄',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 31),
    ),
  ],
  'user2': [
    ChatMessage(
      id: 'gn1',
      text: 'xin chao',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 10),
    ),
    ChatMessage(
      id: 'gn2',
      text: 'Xin chào! Bạn đến từ Việt Nam phải không?',
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 12),
    ),
    ChatMessage(
      id: 'gn3',
      text: 'Đúng rồi! Bạn biết tiếng Việt à? 😮',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 14),
    ),
    ChatMessage(
      id: 'gn4',
      text: "Just a little bit! I'm learning 😁",
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 16),
    ),
    ChatMessage(
      id: 'gn5',
      text: 'I can teach you Vietnamese if you want!',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 18),
    ),
    ChatMessage(
      id: 'gn6',
      text: 'That sounds amazing! Cảm ơn bạn! 🙏',
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 20),
    ),
    ChatMessage(
      id: 'gn7',
      text: 'Không có gì! Let me know when you want to start 😊',
      isMe: false,
      time: DateTime(2026, 7, 17, 14, 22),
    ),
    ChatMessage(
      id: 'gn8',
      text: 'How about now? 😄',
      isMe: true,
      time: DateTime(2026, 7, 17, 14, 27),
    ),
  ],
  'user3': [
    ChatMessage(
      id: 'hl1',
      text: 'halo',
      isMe: false,
      time: DateTime(2026, 7, 15, 10, 0),
    ),
    ChatMessage(
      id: 'hl2',
      text: 'Halo! Apa kabar? 😊',
      isMe: true,
      time: DateTime(2026, 7, 15, 10, 5),
    ),
    ChatMessage(
      id: 'hl3',
      text: 'Baik! Kamu bisa bahasa Indonesia? 🇮🇩',
      isMe: false,
      time: DateTime(2026, 7, 15, 10, 10),
    ),
    ChatMessage(
      id: 'hl4',
      text: 'Sedikit-sedikit 😅 I want to learn more!',
      isMe: true,
      time: DateTime(2026, 7, 15, 10, 15),
    ),
    ChatMessage(
      id: 'hl5',
      text: 'Wah, bagus! We can practice together 🎉',
      isMe: false,
      time: DateTime(2026, 7, 15, 10, 20),
    ),
  ],
  'user4': [
    ChatMessage(
      id: 'et1',
      text: "Hi Ethan! How's your English study going?",
      isMe: true,
      time: DateTime(2026, 7, 14, 9, 0),
    ),
    ChatMessage(
      id: 'et2',
      text: "It's going well! I've been practicing every day 📚",
      isMe: false,
      time: DateTime(2026, 7, 14, 9, 5),
    ),
    ChatMessage(
      id: 'et3',
      text: "That's great! Want to do a speaking exercise?",
      isMe: true,
      time: DateTime(2026, 7, 14, 9, 10),
    ),
    ChatMessage(
      id: 'et4',
      text: 'Sure! What topic should we discuss?',
      isMe: false,
      time: DateTime(2026, 7, 14, 9, 15),
    ),
    ChatMessage(
      id: 'et5',
      text: 'How about travel? Where would you like to visit? ✈️',
      isMe: true,
      time: DateTime(2026, 7, 14, 9, 20),
    ),
    ChatMessage(
      id: 'et6',
      text: 'Indonesia',
      isMe: false,
      time: DateTime(2026, 7, 14, 9, 25),
    ),
    ChatMessage(
      id: 'et7',
      text: 'Indonesia is beautiful! Bali is amazing 🏝️',
      isMe: true,
      time: DateTime(2026, 7, 14, 9, 30),
    ),
  ],
};
