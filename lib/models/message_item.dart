import 'package:flutter/material.dart';

enum MessageType { user, system }

class MessageItem {
  final String id;
  final String name;
  final String avatar;
  final String? avatarUrl;
  final String preview;
  final String time;
  final int unreadCount;
  final bool hasRedDot;
  final MessageType type;
  final Color? iconColor;
  final String? systemIcon;

  /// OpenIM 会话 ID，格式: `si_xxx`（单聊）或 `sg_xxx`（群聊）
  /// 为 null 时表示非 IM 会话（如系统消息）
  final String? conversationID;

  const MessageItem({
    required this.id,
    required this.name,
    required this.avatar,
    this.avatarUrl,
    required this.preview,
    required this.time,
    this.unreadCount = 0,
    this.hasRedDot = false,
    this.type = MessageType.user,
    this.iconColor,
    this.systemIcon,
    this.conversationID,
  });
}

final List<MessageItem> sampleMessages = [
  // -- 功能类消息（置顶） --
  const MessageItem(
    id: 'greet',
    name: '打招呼消息',
    avatar: '👋',
    preview: '記憶.正在找人聊天喔~',
    time: '02:37 下午',
    hasRedDot: true,
    type: MessageType.system,
    iconColor: Color(0xFF4A90D9),
    systemIcon: 'Hi',
  ),
  const MessageItem(
    id: 'speed_match',
    name: '速配记录',
    avatar: '🎬',
    preview: '02:26 下午 你和罗2026进行了速配',
    time: '02:26 下午',
    type: MessageType.system,
    iconColor: Color(0xFFFF7043),
    systemIcon: '⚡',
  ),

  // -- 用户聊天 --
  const MessageItem(
    id: 'user1',
    name: '兰芬 KISMET° 🐰',
    avatar: '👩',
    preview: 'hello',
    time: '02:31 下午',
    unreadCount: 1,
  ),
  const MessageItem(
    id: 'user2',
    name: 'Gonn',
    avatar: '🙂',
    preview: 'xin chao',
    time: '02:27 下午',
    unreadCount: 2,
  ),
  const MessageItem(
    id: 'user3',
    name: 'hyanli',
    avatar: '🧸',
    preview: 'halo',
    time: '星期一',
  ),
  const MessageItem(
    id: 'user4',
    name: 'Ethan',
    avatar: '🧑',
    preview: 'Indonesia',
    time: '星期一',
    unreadCount: 1,
  ),

  // -- 系统类消息 --
  const MessageItem(
    id: 'system_msg',
    name: '系统消息',
    avatar: '🔔',
    preview: '欢迎加入Yeetalk! 🎉🥳结交全球好友，…',
    time: '星期一',
    type: MessageType.system,
    iconColor: Color(0xFFFFB74D),
    systemIcon: '🔔',
  ),
  const MessageItem(
    id: 'yeetalk_team',
    name: 'Yeetalk Team',
    avatar: '💜',
    preview: '您好，这里是Yeetalk智能客服，很高兴为…',
    time: '星期一',
    type: MessageType.system,
    iconColor: Color(0xFF7E57C2),
    systemIcon: '✓',
  ),
];
