import 'package:flutter/material.dart';
import '../models/message_item.dart';
import '../services/openim_service.dart';
import 'chat_page.dart';
import 'search_page.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<MessageItem> _conversations = [];
  final GlobalKey _addButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadConversations();
    _registerListener();
  }

  Future<void> _loadConversations() async {
    // 优先从 OpenIM 加载会话列表
    if (OpenIMService().isConnected) {
      try {
        final imConvs = await OpenIMService().getAllConversations();
        if (imConvs.isNotEmpty) {
          setState(() {
            _conversations = imConvs.map((c) => _toMessageItem(c)).toList();
          });
          return;
        }
      } catch (_) {
        // 加载失败回退 mock
      }
    }

    // 回退到本地 Mock 数据
    setState(() {
      _conversations = List.from(sampleMessages);
    });
  }

  /// 将 OpenIM ConversationInfo 转为 MessageItem
  MessageItem _toMessageItem(dynamic conv) {
    final showName = conv.showName?.toString() ?? '';
    final faceURL = conv.faceURL?.toString() ?? '';
    final latestMsg = conv.latestMsg?.content?.toString() ?? '';
    final unread = conv.unreadCount as int? ?? 0;
    final convID = conv.conversationID?.toString() ?? '';

    // 格式化时间
    final latestSendTime = conv.latestMsg?.sendTime as int? ?? 0;
    final timeStr = _formatTime(latestSendTime);

    return MessageItem(
      id: convID,
      name: showName.isNotEmpty ? showName : 'Unknown',
      avatar: faceURL.isNotEmpty ? faceURL : '👤',
      avatarUrl: faceURL.isNotEmpty ? faceURL : null,
      preview: latestMsg,
      time: timeStr,
      unreadCount: unread,
      conversationID: convID,
    );
  }

  String _formatTime(int timestamp) {
    if (timestamp == 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    if (diff.inDays == 1) return '昨天';
    if (diff.inDays < 7) {
      final weekdays = ['一', '二', '三', '四', '五', '六', '日'];
      return '星期${weekdays[dt.weekday - 1]}';
    }
    return '${dt.month}/${dt.day}';
  }

  void _registerListener() {
    // 监听会话列表变更
    OpenIMService().onConversationChanged = (list) {
      if (list.isNotEmpty) {
        setState(() {
          _conversations = list.map((c) => _toMessageItem(c)).toList();
        });
      }
    };
    // 监听新会话
    OpenIMService().onNewConversation = (list) {
      _loadConversations(); // 简单重新加载
    };
  }

  @override
  void dispose() {
    OpenIMService().onConversationChanged = null;
    OpenIMService().onNewConversation = null;
    super.dispose();
  }

  void _showAddMenu() {
    final RenderBox? button =
        _addButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;

    final Offset offset = button.localToGlobal(Offset.zero);
    final double left = offset.dx;
    final double top = offset.dy + button.size.height + 4;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(left, top, left + 170, top),
      color: const Color(0xFF4A4A4A),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        _buildMenuItem(Icons.chat_bubble_outline_rounded, '发起群聊'),
        _buildMenuItem(Icons.person_add_alt_1_rounded, '添加朋友'),
        _buildMenuItem(Icons.qr_code_scanner_rounded, '扫一扫'),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(IconData icon, String title) {
    return PopupMenuItem<String>(
      value: title,
      height: 44,
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.white),
          const SizedBox(width: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _buildMessageList(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        '消息',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Color(0xFF333333),
        ),
      ),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0.5,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 6),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF7B61FF).withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF7B61FF),
              size: 20,
            ),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SearchPage()));
            },
          ),
        ),
        Container(
          key: _addButtonKey,
          margin: const EdgeInsets.only(right: 12),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF7B61FF).withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.add_rounded,
              color: Color(0xFF7B61FF),
              size: 20,
            ),
            onPressed: () => _showAddMenu(),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: _conversations.length,
      separatorBuilder: (_, __) => const Divider(
        height: 0,
        indent: 72,
        endIndent: 16,
        color: Color(0xFFF0F0F0),
      ),
      itemBuilder: (context, index) {
        return _buildChatRow(context, _conversations[index]);
      },
    );
  }

  Widget _buildChatRow(BuildContext context, MessageItem item) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => ChatPage(contact: item)));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar
              _buildAvatar(item),
              const SizedBox(width: 14),
              // Content
              Expanded(child: _buildContent(item)),
              // Right: unread + time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.time,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFBBBBBB),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (item.hasRedDot)
                    _buildRedDot()
                  else if (item.unreadCount > 0)
                    _buildUnreadBadge(item.unreadCount),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(MessageItem item) {
    if (item.type == MessageType.system && item.iconColor != null) {
      // System messages: colored circle with icon/text
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: item.iconColor!.withAlpha(31),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: item.systemIcon != null
              ? Text(
                  item.systemIcon!,
                  style: TextStyle(
                    fontSize: item.systemIcon!.length > 2 ? 16 : 20,
                    color: item.iconColor,
                  ),
                )
              : Icon(
                  Icons.notifications_outlined,
                  color: item.iconColor,
                  size: 24,
                ),
        ),
      );
    }

    // User messages: avatar with emoji
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F5),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(item.avatar, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  Widget _buildContent(MessageItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        Row(
          children: [
            Flexible(
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: item.hasRedDot || item.unreadCount > 0
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: const Color(0xFF333333),
                ),
              ),
            ),
            // Verified badge for Yeetalk Team
            if (item.id == 'yeetalk_team') ...[
              const SizedBox(width: 4),
              const Icon(Icons.verified, size: 16, color: Color(0xFF7B61FF)),
            ],
          ],
        ),
        const SizedBox(height: 4),
        // Preview
        Text(
          item.preview,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            color: item.hasRedDot || item.unreadCount > 0
                ? const Color(0xFF666666)
                : const Color(0xFF999999),
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildRedDot() {
    return Container(
      width: 9,
      height: 9,
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildUnreadBadge(int count) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
