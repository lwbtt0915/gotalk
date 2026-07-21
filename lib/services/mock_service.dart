import 'api_service.dart';
import '../models/contact_item.dart';

/// 开发阶段 Mock 服务 —— 在真实后端就绪前使用
/// 所有方法签名与 ApiService 保持一致，方便后续切换。
class MockService {
  static final MockService _instance = MockService._();
  factory MockService() => _instance;
  MockService._();

  /// 模拟网络延迟
  Future<void> _delay({int ms = 300}) async {
    await Future.delayed(Duration(milliseconds: ms));
  }

  // ============================================================
  //  聊天列表
  // ============================================================

  Future<ChatListResponse> getChatList({String? authToken}) async {
    await _delay();
    return ChatListResponse(list: _mockChatSessions);
  }

  // ============================================================
  //  聊天消息
  // ============================================================

  Future<ChatMessagesResponse> getChatMessages({
    String? authToken,
    required String chatId,
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay();
    final allMessages = _mockMessagesByChat[chatId] ?? _mockMessagesDefault;
    final start = (page - 1) * pageSize;
    final paged = allMessages.skip(start).take(pageSize).toList();
    return ChatMessagesResponse(
      list: paged,
      total: allMessages.length,
      page: page,
      pageSize: pageSize,
    );
  }

  // ============================================================
  //  发送消息
  // ============================================================

  Future<SendMessageResponse> sendMessage({
    String? authToken,
    required String chatId,
    required String content,
    String type = 'text',
  }) async {
    await _delay(ms: 200);
    // 模拟：将发出的消息追加到本地 mock 列表
    final newMsg = ChatMessageItem(
      msgId: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: chatId,
      senderId: 'me',
      content: content,
      type: type,
      timestamp: DateTime.now(),
      isMe: true,
    );
    _mockMessagesByChat[chatId] = [
      ...(_mockMessagesByChat[chatId] ?? _mockMessagesDefault),
      newMsg,
    ];
    return SendMessageResponse(
      msgId: newMsg.msgId,
      timestamp: newMsg.timestamp,
    );
  }

  // ============================================================
  //  消息搜索
  // ============================================================

  Future<MessageSearchResponse> searchMessages({
    String? authToken,
    String keyword = '',
    String? nickname,
    String? startTime,
    String? endTime,
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay();

    final kw = keyword.toLowerCase();
    DateTime? start;
    DateTime? end;
    if (startTime != null && startTime.isNotEmpty) {
      start = DateTime.tryParse(startTime);
    }
    if (endTime != null && endTime.isNotEmpty) {
      end = DateTime.tryParse(endTime);
    }

    // 从所有 mock 消息中筛选
    final allItems = <MessageSearchItem>[];
    for (final entry in _mockMessagesByChat.entries) {
      final chatId = entry.key;
      // 根据 chatId 找到会话名称和头像
      final session = _mockChatSessions
          .where((s) => s.chatId == chatId)
          .firstOrNull;
      final partnerName = session?.partnerName ?? '';
      final partnerAvatar = session?.partnerAvatar ?? '';

      for (final msg in entry.value) {
        final content = msg.content.toLowerCase();

        // 关键词匹配（内容或昵称）
        final matchKeyword =
            kw.isEmpty ||
            content.contains(kw) ||
            (partnerName.toLowerCase().contains(kw));
        // 昵称筛选
        final matchNickname =
            nickname == null ||
            nickname.isEmpty ||
            partnerName.toLowerCase().contains(nickname.toLowerCase());
        // 时间筛选
        final matchStart = start == null || !msg.timestamp.isBefore(start);
        final matchEnd = end == null || !msg.timestamp.isAfter(end);

        if (matchKeyword && matchNickname && matchStart && matchEnd) {
          allItems.add(
            MessageSearchItem(
              msgId: msg.msgId,
              conversationID: msg.chatId,
              partnerName: partnerName,
              partnerAvatar: partnerAvatar,
              content: msg.content,
              type: msg.type,
              timestamp: msg.timestamp,
            ),
          );
        }
      }
    }

    // 按时间倒序
    allItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final total = allItems.length;
    final startIdx = (page - 1) * pageSize;
    final paged = allItems.skip(startIdx).take(pageSize).toList();

    return MessageSearchResponse(
      list: paged,
      total: total,
      page: page,
      pageSize: pageSize,
    );
  }

  // ============================================================
  //  通讯录
  // ============================================================

  /// 获取通讯录联系人列表
  Future<ContactListResponse> getContacts({
    String? authToken,
    int page = 1,
    int pageSize = 50,
  }) async {
    await _delay();
    final start = (page - 1) * pageSize;
    final paged = sampleContacts.skip(start).take(pageSize).toList();
    return ContactListResponse(
      list: paged,
      total: sampleContacts.length,
      page: page,
      pageSize: pageSize,
    );
  }

  /// 搜索通讯录联系人（按用户名或昵称）
  Future<ContactListResponse> searchContacts({
    String? authToken,
    required String keyword,
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay();
    final kw = keyword.toLowerCase();
    final filtered = sampleContacts.where((c) {
      return c.name.toLowerCase().contains(kw) ||
          (c.remark?.toLowerCase().contains(kw) ?? false);
    }).toList();

    final start = (page - 1) * pageSize;
    final paged = filtered.skip(start).take(pageSize).toList();
    return ContactListResponse(
      list: paged,
      total: filtered.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

// ============================================================
//  Mock 聊天会话列表
// ============================================================

const List<ChatSessionItem> _mockChatSessions = [
  ChatSessionItem(
    chatId: 'chat_lanfen',
    partnerId: 'user1',
    partnerName: '兰芬 KISMET° 🐰',
    partnerAvatar: '👩',
    lastMessage: 'hello',
    lastTime: '02:31 下午',
    unreadCount: 1,
    isOnline: true,
  ),
  ChatSessionItem(
    chatId: 'chat_gonn',
    partnerId: 'user2',
    partnerName: 'Gonn',
    partnerAvatar: '🙂',
    lastMessage: 'xin chao',
    lastTime: '02:27 下午',
    unreadCount: 2,
    isOnline: true,
  ),
  ChatSessionItem(
    chatId: 'chat_hyanli',
    partnerId: 'user3',
    partnerName: 'hyanli',
    partnerAvatar: '🧸',
    lastMessage: 'halo',
    lastTime: '星期一',
    unreadCount: 0,
    isOnline: false,
  ),
  ChatSessionItem(
    chatId: 'chat_ethan',
    partnerId: 'user4',
    partnerName: 'Ethan',
    partnerAvatar: '🧑',
    lastMessage: 'Indonesia',
    lastTime: '星期一',
    unreadCount: 1,
    isOnline: false,
  ),
  ChatSessionItem(
    chatId: 'chat_speed',
    partnerId: 'speed_001',
    partnerName: '罗2026',
    partnerAvatar: '🎬',
    lastMessage: '02:26 下午 你和罗2026进行了速配',
    lastTime: '02:26 下午',
    unreadCount: 0,
    isOnline: false,
  ),
  ChatSessionItem(
    chatId: 'chat_system',
    partnerId: 'system',
    partnerName: '系统消息',
    partnerAvatar: '🔔',
    lastMessage: '欢迎加入Yeetalk! 🎉🥳结交全球好友，…',
    lastTime: '星期一',
    unreadCount: 0,
    isOnline: false,
  ),
  ChatSessionItem(
    chatId: 'chat_yeetalk',
    partnerId: 'yeetalk_team',
    partnerName: 'Yeetalk Team',
    partnerAvatar: '💜',
    lastMessage: '您好，这里是Yeetalk智能客服，很高兴为…',
    lastTime: '星期一',
    unreadCount: 0,
    isOnline: false,
  ),
];

// ============================================================
//  Mock 聊天消息（按会话 ID 分组）
// ============================================================

final List<ChatMessageItem> _mockMessagesDefault = [
  ChatMessageItem(
    msgId: 'msg_001',
    chatId: 'default',
    senderId: 'partner',
    content: 'hi',
    type: 'text',
    timestamp: DateTime(2026, 7, 13, 9, 25),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'msg_002',
    chatId: 'default',
    senderId: 'me',
    content: 'where are you from',
    type: 'text',
    timestamp: DateTime(2026, 7, 13, 16, 30),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'msg_003',
    chatId: 'default',
    senderId: 'partner',
    content: 'Indonesia',
    type: 'text',
    timestamp: DateTime(2026, 7, 13, 16, 31),
    isMe: false,
  ),
];

// ---- 兰芬的聊天记录 ----
final List<ChatMessageItem> _mockMessagesLanfen = [
  ChatMessageItem(
    msgId: 'lf_001',
    chatId: 'chat_lanfen',
    senderId: 'user1',
    content: 'hello',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 15),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'lf_002',
    chatId: 'chat_lanfen',
    senderId: 'me',
    content: 'Hi! Nice to meet you 😊',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 16),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'lf_003',
    chatId: 'chat_lanfen',
    senderId: 'user1',
    content: 'Where are you from?',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 18),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'lf_004',
    chatId: 'chat_lanfen',
    senderId: 'me',
    content: "I'm from China 🇨🇳",
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 19),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'lf_005',
    chatId: 'chat_lanfen',
    senderId: 'user1',
    content: 'Cool! I love Chinese culture ❤️',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 22),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'lf_006',
    chatId: 'chat_lanfen',
    senderId: 'me',
    content: 'Thank you! Would you like to practice Chinese together?',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 25),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'lf_007',
    chatId: 'chat_lanfen',
    senderId: 'user1',
    content: 'Yes, that would be great! 🎉',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 28),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'lf_008',
    chatId: 'chat_lanfen',
    senderId: 'me',
    content: 'Let\'s start with basic greetings. 你好！',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 30),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'lf_009',
    chatId: 'chat_lanfen',
    senderId: 'user1',
    content: '你好！ Nǐ hǎo! 😄',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 31),
    isMe: false,
  ),
];

// ---- Gonn 的聊天记录 ----
final List<ChatMessageItem> _mockMessagesGonn = [
  ChatMessageItem(
    msgId: 'gn_001',
    chatId: 'chat_gonn',
    senderId: 'user2',
    content: 'xin chao',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 10),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'gn_002',
    chatId: 'chat_gonn',
    senderId: 'me',
    content: 'Xin chào! Bạn đến từ Việt Nam phải không?',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 12),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'gn_003',
    chatId: 'chat_gonn',
    senderId: 'user2',
    content: 'Đúng rồi! Bạn biết tiếng Việt à? 😮',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 14),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'gn_004',
    chatId: 'chat_gonn',
    senderId: 'me',
    content: 'Just a little bit! I\'m learning 😁',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 16),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'gn_005',
    chatId: 'chat_gonn',
    senderId: 'user2',
    content: 'I can teach you Vietnamese if you want!',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 18),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'gn_006',
    chatId: 'chat_gonn',
    senderId: 'me',
    content: 'That sounds amazing! Cảm ơn bạn! 🙏',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 20),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'gn_007',
    chatId: 'chat_gonn',
    senderId: 'user2',
    content: 'Không có gì! Let me know when you want to start 😊',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 22),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'gn_008',
    chatId: 'chat_gonn',
    senderId: 'me',
    content: 'How about now? 😄',
    type: 'text',
    timestamp: DateTime(2026, 7, 17, 14, 27),
    isMe: true,
  ),
];

// ---- hyanli 的聊天记录 ----
final List<ChatMessageItem> _mockMessagesHyanli = [
  ChatMessageItem(
    msgId: 'hl_001',
    chatId: 'chat_hyanli',
    senderId: 'user3',
    content: 'halo',
    type: 'text',
    timestamp: DateTime(2026, 7, 15, 10, 0),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'hl_002',
    chatId: 'chat_hyanli',
    senderId: 'me',
    content: 'Halo! Apa kabar? 😊',
    type: 'text',
    timestamp: DateTime(2026, 7, 15, 10, 5),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'hl_003',
    chatId: 'chat_hyanli',
    senderId: 'user3',
    content: 'Baik! Kamu bisa bahasa Indonesia? 🇮🇩',
    type: 'text',
    timestamp: DateTime(2026, 7, 15, 10, 10),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'hl_004',
    chatId: 'chat_hyanli',
    senderId: 'me',
    content: 'Sedikit-sedikit 😅 I want to learn more!',
    type: 'text',
    timestamp: DateTime(2026, 7, 15, 10, 15),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'hl_005',
    chatId: 'chat_hyanli',
    senderId: 'user3',
    content: 'Wah, bagus! We can practice together 🎉',
    type: 'text',
    timestamp: DateTime(2026, 7, 15, 10, 20),
    isMe: false,
  ),
];

// ---- Ethan 的聊天记录 ----
final List<ChatMessageItem> _mockMessagesEthan = [
  ChatMessageItem(
    msgId: 'et_001',
    chatId: 'chat_ethan',
    senderId: 'me',
    content: 'Hi Ethan! How\'s your English study going?',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 0),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'et_002',
    chatId: 'chat_ethan',
    senderId: 'user4',
    content: "It's going well! I've been practicing every day 📚",
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 5),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'et_003',
    chatId: 'chat_ethan',
    senderId: 'me',
    content: 'That\'s great! Want to do a speaking exercise?',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 10),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'et_004',
    chatId: 'chat_ethan',
    senderId: 'user4',
    content: 'Sure! What topic should we discuss?',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 15),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'et_005',
    chatId: 'chat_ethan',
    senderId: 'me',
    content: 'How about travel? Where would you like to visit? ✈️',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 20),
    isMe: true,
  ),
  ChatMessageItem(
    msgId: 'et_006',
    chatId: 'chat_ethan',
    senderId: 'user4',
    content: 'Indonesia',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 25),
    isMe: false,
  ),
  ChatMessageItem(
    msgId: 'et_007',
    chatId: 'chat_ethan',
    senderId: 'me',
    content: 'Indonesia is beautiful! I\'ve heard Bali is amazing 🏝️',
    type: 'text',
    timestamp: DateTime(2026, 7, 14, 9, 30),
    isMe: true,
  ),
];

/// 会话 ID → 消息列表的映射表
final Map<String, List<ChatMessageItem>> _mockMessagesByChat = {
  'chat_lanfen': _mockMessagesLanfen,
  'chat_gonn': _mockMessagesGonn,
  'chat_hyanli': _mockMessagesHyanli,
  'chat_ethan': _mockMessagesEthan,
};
