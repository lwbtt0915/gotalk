import 'package:flutter_openim_sdk/flutter_openim_sdk.dart';

/// OpenIM SDK 统一管理服务
/// 负责初始化、登录、消息监听、会话监听等
class OpenIMService {
  static final OpenIMService _instance = OpenIMService._();
  factory OpenIMService() => _instance;
  OpenIMService._();

  // ============================================================
  //  状态
  // ============================================================

  bool _isInitialized = false;
  bool _isConnected = false;
  String? _currentUserID;

  bool get isInitialized => _isInitialized;
  bool get isConnected => _isConnected;
  String? get currentUserID => _currentUserID;

  // ============================================================
  //  连接回调
  // ============================================================

  void Function()? onConnectSuccess;
  void Function()? onConnecting;
  void Function(int? code, String? msg)? onConnectFailed;
  void Function()? onKickedOffline;
  void Function()? onUserTokenExpired;
  void Function()? onUserTokenInvalid;

  // ============================================================
  //  消息回调
  // ============================================================

  /// 收到新消息
  void Function(Message msg)? onRecvNewMessage;

  /// 消息已读回执
  void Function(List<ReadReceiptInfo> list)? onRecvC2CReadReceipt;

  /// 消息撤回
  void Function(RevokedInfo info)? onNewRecvMessageRevoked;

  // ============================================================
  //  会话回调
  // ============================================================

  /// 会话列表变更
  void Function(List<ConversationInfo> list)? onConversationChanged;

  /// 新会话
  void Function(List<ConversationInfo> list)? onNewConversation;

  /// 未读消息数变化
  void Function(int count)? onTotalUnreadChanged;

  // ============================================================
  //  好友回调
  // ============================================================

  /// 好友申请
  void Function(FriendApplicationInfo info)? onFriendApplicationAdded;

  /// 好友信息变更
  void Function(FriendInfo info)? onFriendInfoChanged;

  // ============================================================
  //  初始化
  // ============================================================

  /// 初始化 OpenIM SDK
  /// [platformID] 平台 ID，参照 IMPlatform 类（1=iOS, 2=Android）
  /// [apiAddr] 业务服务 API 地址
  /// [wsAddr] WebSocket 地址
  /// [dataDir] 数据存储路径
  Future<bool> initSDK({
    required int platformID,
    required String apiAddr,
    required String wsAddr,
    required String dataDir,
    int logLevel = 6,
  }) async {
    if (_isInitialized) return true;

    try {
      final result = await OpenIM.iMManager.initSDK(
        platformID: platformID,
        apiAddr: apiAddr,
        wsAddr: wsAddr,
        dataDir: dataDir,
        logLevel: logLevel,
        listener: OnConnectListener(
          onConnectSuccess: () {
            _isConnected = true;
            onConnectSuccess?.call();
          },
          onConnecting: () {
            _isConnected = false;
            onConnecting?.call();
          },
          onConnectFailed: (code, errorMsg) {
            _isConnected = false;
            onConnectFailed?.call(code, errorMsg);
          },
          onUserTokenExpired: () {
            _isConnected = false;
            onUserTokenExpired?.call();
          },
          onUserTokenInvalid: () {
            _isConnected = false;
            onUserTokenInvalid?.call();
          },
          onKickedOffline: () {
            _isConnected = false;
            onKickedOffline?.call();
          },
        ),
      );

      if (result != null) {
        _isInitialized = true;
        _setupListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('[OpenIM] initSDK error: $e');
      return false;
    }
  }

  /// 注册各类事件监听
  void _setupListeners() {
    // --- 消息监听 ---
    OpenIM.iMManager.messageManager.setAdvancedMsgListener(
      OnAdvancedMsgListener(
        onRecvNewMessage: (msg) {
          onRecvNewMessage?.call(msg);
        },
        onRecvC2CReadReceipt: (list) {
          onRecvC2CReadReceipt?.call(list);
        },
        onNewRecvMessageRevoked: (info) {
          onNewRecvMessageRevoked?.call(info);
        },
      ),
    );

    // --- 会话监听 ---
    OpenIM.iMManager.conversationManager.setConversationListener(
      OnConversationListener(
        onConversationChanged: (list) {
          onConversationChanged?.call(list);
        },
        onNewConversation: (list) {
          onNewConversation?.call(list);
        },
        onTotalUnreadMessageCountChanged: (count) {
          onTotalUnreadChanged?.call(count);
        },
      ),
    );

    // --- 好友监听 ---
    OpenIM.iMManager.friendshipManager.setFriendshipListener(
      OnFriendshipListener(
        onFriendApplicationAdded: (info) {
          onFriendApplicationAdded?.call(info);
        },
        onFriendInfoChanged: (info) {
          onFriendInfoChanged?.call(info);
        },
      ),
    );
  }

  // ============================================================
  //  登录 / 登出
  // ============================================================

  /// 登录 OpenIM
  /// [userID] 业务服务返回的 userID
  /// [token] 业务服务根据 secret 签发的 token
  Future<UserInfo> login({
    required String userID,
    required String token,
  }) async {
    final userInfo = await OpenIM.iMManager.login(
      userID: userID,
      token: token,
    );
    _currentUserID = userID;
    return userInfo;
  }

  /// 登出 OpenIM
  Future<void> logout() async {
    await OpenIM.iMManager.logout();
    _isConnected = false;
    _currentUserID = null;
  }

  // ============================================================
  //  消息操作
  // ============================================================

  /// 获取历史消息
  Future<List<Message>> getHistoryMessages({
    required String conversationID,
    int count = 40,
  }) async {
    final result = await OpenIM.iMManager.messageManager
        .getAdvancedHistoryMessageList(
      conversationID: conversationID,
      count: count,
    );
    return result.messageList ?? [];
  }

  /// 发送文本消息
  /// [conversationID] 会话 ID
  /// [text] 消息文本
  /// [recvUserID] 接收者 userID（单聊必传）
  Future<Message> sendTextMessage({
    required String conversationID,
    required String text,
    String? recvUserID,
  }) async {
    final msg = await OpenIM.iMManager.messageManager.createTextMessage(
      text: text,
    );
    final result = await OpenIM.iMManager.messageManager.sendMessage(
      message: msg,
      offlinePushInfo: OfflinePushInfo(
        title: '新消息',
        desc: text,
      ),
      userID: recvUserID,
    );
    return result;
  }

  // ============================================================
  //  会话操作
  // ============================================================

  /// 获取所有会话列表
  Future<List<ConversationInfo>> getAllConversations() async {
    return await OpenIM.iMManager.conversationManager.getAllConversationList();
  }

  /// 获取未读消息总数
  Future<dynamic> getTotalUnreadCount() async {
    return await OpenIM.iMManager.conversationManager.getTotalUnreadMsgCount();
  }

  /// 标记会话已读
  Future<void> markConversationRead(String conversationID) async {
    await OpenIM.iMManager.conversationManager.markConversationMessageAsRead(
      conversationID: conversationID,
    );
  }

  // ============================================================
  //  用户信息
  // ============================================================

  /// 获取当前登录用户信息
  Future<UserInfo> getSelfUserInfo() async {
    return await OpenIM.iMManager.userManager.getSelfUserInfo();
  }
}
