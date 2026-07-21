import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/message_item.dart';
import '../services/openim_service.dart';

class ChatPage extends StatefulWidget {
  final MessageItem contact;

  const ChatPage({super.key, required this.contact});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Color _myBubbleColor = const Color(0xFF7B61FF);

  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [];
    _loadMessages();
    _registerIMListener();
  }

  /// 加载消息：优先从 OpenIM 拉取，失败则回退到本地 mock
  Future<void> _loadMessages() async {
    // 优先尝试 OpenIM 加载
    final convID = widget.contact.conversationID;
    if (convID != null && OpenIMService().isConnected) {
      try {
        final imMessages = await OpenIMService().getHistoryMessages(
          conversationID: convID,
          count: 50,
        );
        if (imMessages.isNotEmpty) {
          setState(() {
            _messages = imMessages.map((m) => _toChatMessage(m)).toList();
          });
          _scrollToBottom();
          return;
        }
      } catch (_) {
        // OpenIM 加载失败，回退 mock
      }
    }

    // 回退：本地 mock 数据
    setState(() {
      _messages = List.from(
        chatMessagesByContact[widget.contact.id] ?? sampleChatMessages,
      );
    });
  }

  /// 将 OpenIM Message 转为 ChatMessage
  ChatMessage _toChatMessage(dynamic msg) {
    final isMe = msg.sendID == OpenIMService().currentUserID;
    final sendTime = DateTime.fromMillisecondsSinceEpoch(
      msg.sendTime ?? DateTime.now().millisecondsSinceEpoch,
    );
    return ChatMessage(
      id: msg.clientMsgID ?? '',
      text: msg.content ?? '',
      isMe: isMe,
      time: sendTime,
    );
  }

  /// 注册 IM 消息监听
  void _registerIMListener() {
    OpenIMService().onRecvNewMessage = (msg) {
      // 只处理当前联系人的消息（通过 sendID 匹配）
      final contactID = widget.contact.id;
      if (msg.sendID == contactID || msg.recvID == contactID) {
        setState(() {
          _messages.add(_toChatMessage(msg));
        });
        _scrollToBottom();
      }
    };
  }

  @override
  void dispose() {
    // 取消当前会话的消息监听
    OpenIMService().onRecvNewMessage = null;
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final convID = widget.contact.conversationID;
    final now = DateTime.now();
    final localId = 'msg_${now.millisecondsSinceEpoch}';

    // 先本地展示
    setState(() {
      _messages.add(
        ChatMessage(id: localId, text: text, isMe: true, time: now),
      );
    });
    _msgController.clear();
    _scrollToBottom();

    // 通过 OpenIM 发送
    if (convID != null && OpenIMService().isConnected) {
      OpenIMService()
          .sendTextMessage(
            conversationID: convID,
            text: text,
            recvUserID: widget.contact.id,
          )
          .then((_) {
            // 发送成功
          })
          .catchError((_) {
            // 发送失败可在这里做标记（后续可扩展）
            return null;
          });
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_rounded,
          color: Color(0xFF333333),
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                widget.contact.avatar,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            widget.contact.name,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      elevation: 0.5,
      actions: [
        IconButton(
          icon: const Icon(
            Icons.call_outlined,
            color: Color(0xFF666666),
            size: 22,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(
            Icons.more_horiz_rounded,
            color: Color(0xFF666666),
            size: 24,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        final showTimeDivider = _shouldShowTimeDivider(index);
        return Column(
          children: [
            if (showTimeDivider) _buildTimeDivider(msg.time),
            _buildBubble(msg),
          ],
        );
      },
    );
  }

  bool _shouldShowTimeDivider(int index) {
    if (index == 0) return true;
    final prev = _messages[index - 1];
    final curr = _messages[index];
    return curr.time.difference(prev.time).inHours >= 1;
  }

  Widget _buildTimeDivider(DateTime time) {
    final weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    final wd = weekdays[time.weekday - 1];
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(
        '星期$wd—$hour:$minute 上午',
        style: const TextStyle(fontSize: 11, color: Color(0xFFBBBBBB)),
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: msg.isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: msg.isMe ? _buildMyBubble(msg) : _buildOtherBubble(msg),
      ),
    );
  }

  List<Widget> _buildOtherBubble(ChatMessage msg) {
    return [
      // AI / avatar icon
      Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EAF6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: Text(
            'AI',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF5C6BC0),
            ),
          ),
        ),
      ),
      // Message bubble
      Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
          ),
          child: Text(
            msg.text,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF333333),
              height: 1.4,
            ),
          ),
        ),
      ),
      const SizedBox(width: 56),
    ];
  }

  List<Widget> _buildMyBubble(ChatMessage msg) {
    return [
      const SizedBox(width: 56),
      Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: _myBubbleColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            msg.text,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      ),
      // My avatar on right
      Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.only(left: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: Icon(Icons.person_rounded, size: 16, color: Color(0xFFFF9800)),
        ),
      ),
    ];
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Translation control
              _buildTranslateBar(),
              const SizedBox(height: 8),
              // Input row
              _buildInputRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTranslateBar() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF0EEFF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'EN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7B61FF),
                ),
              ),
              Icon(
                Icons.swap_horiz_rounded,
                size: 14,
                color: Color(0xFF7B61FF),
              ),
              Text(
                '翻译...',
                style: TextStyle(fontSize: 12, color: Color(0xFF7B61FF)),
              ),
            ],
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.keyboard_arrow_up_rounded,
          color: Color(0xFFCCCCCC),
          size: 20,
        ),
      ],
    );
  }

  Widget _buildInputRow() {
    return Row(
      children: [
        // Microphone
        _inputActionBtn(Icons.keyboard_voice_rounded),
        const SizedBox(width: 2),
        // Text field
        Expanded(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              controller: _msgController,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: '发消息...',
                hintStyle: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 2),
        // Image
        _inputActionBtn(Icons.image_outlined),
        const SizedBox(width: 2),
        // Emoji / sticker
        _inputActionBtn(Icons.emoji_emotions_outlined),
        const SizedBox(width: 2),
        // Call shortcut
        _inputActionBtn(Icons.call_outlined),
        const SizedBox(width: 2),
        // Gift
        _inputActionBtn(Icons.card_giftcard_outlined),
        const SizedBox(width: 2),
        // Heart
        _inputActionBtn(Icons.favorite_border_rounded),
        const SizedBox(width: 4),
        // Send button
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: _msgController.text.trim().isEmpty
                ? null
                : () => _sendMessage(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7B61FF),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFBBBBBB),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              '发送',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  Widget _inputActionBtn(IconData icon) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: const Color(0xFF888888), size: 22),
        onPressed: () {},
      ),
    );
  }
}
