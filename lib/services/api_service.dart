import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_info.dart';
import '../models/contact_item.dart';

class ApiService {
  // TODO: 上线前替换为正式服务器地址
  // Android 模拟器中 10.0.2.2 等同宿主机 localhost
  static const String _baseUrl = 'http://localhost:8080';

  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  /// 登录 / 注册接口
  /// [account] 可以是手机号或邮箱
  /// [password] 密码
  /// 返回 `(UserInfo, String authToken, String? imToken)`
  Future<({UserInfo userInfo, String authToken, String? imToken})> login({
    required String account,
    required String password,
  }) async {
    // 自动判断是手机号还是邮箱
    final isPhone = RegExp(r'^\d{11}$').hasMatch(account);
    final body = <String, String>{'password': password};
    if (isPhone) {
      body['phone'] = account;
    } else {
      body['email'] = account;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/gotalk/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // 提取 userInfo
      final userInfoJson = data['userInfo'] as Map<String, dynamic>?;
      if (userInfoJson == null) {
        throw ApiException(400, '返回数据缺少 userInfo');
      }

      // 提取 authToken
      final authToken = data['authToken']?.toString() ?? '';
      if (authToken.isEmpty) {
        throw ApiException(400, '返回数据缺少 authToken');
      }

      // 提取 imToken（后端签发 OpenIM 登录 token）
      final imToken = data['imToken']?.toString();

      return (
        userInfo: UserInfo.fromJson(userInfoJson),
        authToken: authToken,
        imToken: imToken,
      );
    } else {
      String message;
      try {
        final errorBody = jsonDecode(response.body);
        message = errorBody['message']?.toString() ?? '登录失败';
      } catch (_) {
        message = '登录失败 (${response.statusCode})';
      }
      throw ApiException(response.statusCode, message);
    }
  }

  // ============================================================
  //  聊天相关接口
  // ============================================================

  /// 获取聊天会话列表
  /// [authToken] 登录凭证
  Future<ChatListResponse> getChatList({required String authToken}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/gotalk/api/chat/list'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ChatListResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }

  /// 获取某个会话的聊天消息（分页）
  /// [chatId] 会话 ID
  /// [page] 页码，从 1 开始
  /// [pageSize] 每页数量
  Future<ChatMessagesResponse> getChatMessages({
    required String authToken,
    required String chatId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse('$_baseUrl/gotalk/api/chat/messages').replace(
      queryParameters: {
        'chatId': chatId,
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ChatMessagesResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }

  /// 发送消息
  /// [chatId] 会话 ID
  /// [content] 消息内容
  /// [type] 消息类型：text / image / voice，默认 text
  Future<SendMessageResponse> sendMessage({
    required String authToken,
    required String chatId,
    required String content,
    String type = 'text',
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/gotalk/api/chat/send'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({'chatId': chatId, 'content': content, 'type': type}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return SendMessageResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }

  /// 统一解析错误响应
  ApiException _parseError(http.Response response) {
    String message;
    try {
      final errorBody = jsonDecode(response.body);
      message = errorBody['message']?.toString() ?? '请求失败';
    } catch (_) {
      message = '请求失败 (${response.statusCode})';
    }
    return ApiException(response.statusCode, message);
  }

  // ============================================================
  //  通讯录接口
  // ============================================================

  /// 获取通讯录联系人列表（分页）
  /// [page] 页码，从 1 开始
  /// [pageSize] 每页数量，默认 50
  Future<ContactListResponse> getContacts({
    required String authToken,
    int page = 1,
    int pageSize = 50,
  }) async {
    final uri = Uri.parse('$_baseUrl/gotalk/api/contacts').replace(
      queryParameters: {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ContactListResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }

  /// 搜索通讯录联系人
  /// [keyword] 搜索关键词（匹配用户名或昵称）
  /// [page] 页码，从 1 开始
  /// [pageSize] 每页数量，默认 20
  Future<ContactListResponse> searchContacts({
    required String authToken,
    required String keyword,
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse('$_baseUrl/gotalk/api/contacts/search').replace(
      queryParameters: {
        'keyword': keyword,
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ContactListResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }

  // ============================================================
  //  消息搜索接口
  // ============================================================

  /// 搜索消息
  /// [keyword] 搜索关键词（匹配消息内容或用户昵称）
  /// [nickname] 按用户昵称筛选（可选）
  /// [startTime] 起始时间（可选，ISO 8601 格式）
  /// [endTime] 结束时间（可选，ISO 8601 格式）
  Future<MessageSearchResponse> searchMessages({
    required String authToken,
    String keyword = '',
    String? nickname,
    String? startTime,
    String? endTime,
    int page = 1,
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'keyword': keyword,
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (nickname != null && nickname.isNotEmpty) {
      params['nickname'] = nickname;
    }
    if (startTime != null && startTime.isNotEmpty) {
      params['startTime'] = startTime;
    }
    if (endTime != null && endTime.isNotEmpty) {
      params['endTime'] = endTime;
    }

    final uri = Uri.parse(
      '$_baseUrl/gotalk/api/message/search',
    ).replace(queryParameters: params);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return MessageSearchResponse.fromJson(data);
    } else {
      throw _parseError(response);
    }
  }
}

// ============================================================
//  聊天接口响应模型
// ============================================================

/// 聊天会话列表响应
class ChatListResponse {
  final List<ChatSessionItem> list;

  const ChatListResponse({required this.list});

  factory ChatListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data']?['list'] as List<dynamic>? ?? [];
    return ChatListResponse(
      list: rawList
          .map((e) => ChatSessionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// 聊天会话项
class ChatSessionItem {
  final String chatId;
  final String partnerId;
  final String partnerName;
  final String partnerAvatar;
  final String? partnerAvatarUrl;
  final String lastMessage;
  final String lastTime;
  final int unreadCount;
  final bool isOnline;

  const ChatSessionItem({
    required this.chatId,
    required this.partnerId,
    required this.partnerName,
    required this.partnerAvatar,
    this.partnerAvatarUrl,
    required this.lastMessage,
    required this.lastTime,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  factory ChatSessionItem.fromJson(Map<String, dynamic> json) {
    return ChatSessionItem(
      chatId: json['chatId']?.toString() ?? '',
      partnerId: json['partnerId']?.toString() ?? '',
      partnerName: json['partnerName']?.toString() ?? '',
      partnerAvatar: json['partnerAvatar']?.toString() ?? '',
      partnerAvatarUrl: json['partnerAvatarUrl']?.toString(),
      lastMessage: json['lastMessage']?.toString() ?? '',
      lastTime: json['lastTime']?.toString() ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
    );
  }
}

/// 聊天消息列表响应
class ChatMessagesResponse {
  final List<ChatMessageItem> list;
  final int total;
  final int page;
  final int pageSize;

  const ChatMessagesResponse({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory ChatMessagesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final rawList = data['list'] as List<dynamic>? ?? [];
    return ChatMessagesResponse(
      list: rawList
          .map((e) => ChatMessageItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: data['total'] as int? ?? 0,
      page: data['page'] as int? ?? 1,
      pageSize: data['pageSize'] as int? ?? 20,
    );
  }
}

/// 聊天消息项（API 返回格式）
class ChatMessageItem {
  final String msgId;
  final String chatId;
  final String senderId;
  final String content;
  final String type; // text / image / voice
  final DateTime timestamp;
  final bool isMe;

  const ChatMessageItem({
    required this.msgId,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.type = 'text',
    required this.timestamp,
    this.isMe = false,
  });

  factory ChatMessageItem.fromJson(Map<String, dynamic> json) {
    return ChatMessageItem(
      msgId: json['msgId']?.toString() ?? '',
      chatId: json['chatId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      isMe: json['isMe'] as bool? ?? false,
    );
  }
}

/// 发送消息响应
class SendMessageResponse {
  final String msgId;
  final DateTime timestamp;

  const SendMessageResponse({required this.msgId, required this.timestamp});

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return SendMessageResponse(
      msgId: data['msgId']?.toString() ?? '',
      timestamp:
          DateTime.tryParse(data['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

// ============================================================
//  消息搜索响应模型
// ============================================================

/// 消息搜索结果响应
class MessageSearchResponse {
  final List<MessageSearchItem> list;
  final int total;
  final int page;
  final int pageSize;

  const MessageSearchResponse({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory MessageSearchResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final rawList = data['list'] as List<dynamic>? ?? [];
    return MessageSearchResponse(
      list: rawList
          .map((e) => MessageSearchItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: data['total'] as int? ?? 0,
      page: data['page'] as int? ?? 1,
      pageSize: data['pageSize'] as int? ?? 20,
    );
  }
}

/// 消息搜索结果项
class MessageSearchItem {
  final String msgId;
  final String conversationID;
  final String partnerName;
  final String partnerAvatar;
  final String content;
  final String type;
  final DateTime timestamp;

  const MessageSearchItem({
    required this.msgId,
    required this.conversationID,
    required this.partnerName,
    required this.partnerAvatar,
    required this.content,
    this.type = 'text',
    required this.timestamp,
  });

  factory MessageSearchItem.fromJson(Map<String, dynamic> json) {
    return MessageSearchItem(
      msgId: json['msgId']?.toString() ?? '',
      conversationID: json['conversationID']?.toString() ?? '',
      partnerName: json['partnerName']?.toString() ?? '',
      partnerAvatar: json['partnerAvatar']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
