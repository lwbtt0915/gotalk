import 'package:flutter/material.dart';
import '../models/message_item.dart';
import 'chat_page.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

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
          margin: const EdgeInsets.only(right: 12),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF7B61FF).withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add_rounded, color: Color(0xFF7B61FF), size: 20),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: sampleMessages.length,
      separatorBuilder: (_, __) => const Divider(
        height: 0,
        indent: 72,
        endIndent: 16,
        color: Color(0xFFF0F0F0),
      ),
      itemBuilder: (context, index) {
        return _buildChatRow(context, sampleMessages[index]);
      },
    );
  }

  Widget _buildChatRow(BuildContext context, MessageItem item) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChatPage(contact: item),
            ),
          );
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
              : Icon(Icons.notifications_outlined, color: item.iconColor, size: 24),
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
                  fontWeight:
                      item.hasRedDot || item.unreadCount > 0 ? FontWeight.w600 : FontWeight.w500,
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
            color:
                item.hasRedDot || item.unreadCount > 0 ? const Color(0xFF666666) : const Color(0xFF999999),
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