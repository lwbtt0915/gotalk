import 'package:flutter/material.dart';
import '../models/message_item.dart';
import '../services/api_service.dart';
import '../services/mock_service.dart';
import 'chat_page.dart';

/// 消息搜索页面 —— 支持按关键词、用户昵称、时间范围搜索
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final Color _primaryColor = const Color(0xFF7B61FF);

  List<MessageSearchItem> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  // 筛选条件
  String _nickname = '';

  @override
  void initState() {
    super.initState();
    // 自动聚焦搜索框
    Future.delayed(const Duration(milliseconds: 300), () {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _doSearch() async {
    final keyword = _searchController.text.trim();
    if (keyword.isEmpty && _nickname.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final response = await MockService().searchMessages(
        keyword: keyword,
        nickname: _nickname.isNotEmpty ? _nickname : null,
      );
      setState(() {
        _results = response.list;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _nickname = '';
    });
    _doSearch();
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    if (diff.inDays == 1) return '昨天';
    return '${dt.month}/${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF333333),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6FA),
            borderRadius: BorderRadius.circular(18),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              hintText: '搜索消息内容或用户昵称...',
              hintStyle: TextStyle(fontSize: 13, color: Color(0xFFBBBBBB)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: (_) => _doSearch(),
          ),
        ),
        actions: [
          if (_searchController.text.isNotEmpty || _nickname.isNotEmpty)
            TextButton(
              onPressed: () {
                _searchController.clear();
                _clearFilters();
              },
              child: const Text(
                '清除',
                style: TextStyle(color: Color(0xFF7B61FF), fontSize: 14),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final hasFilters = _nickname.isNotEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: hasFilters ? 44 : 0,
      child: hasFilters
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (_nickname.isNotEmpty)
                    _buildFilterChip('昵称: $_nickname', () {
                      setState(() => _nickname = '');
                      _doSearch();
                    }),

                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: _clearFilters,
                    child: const Text(
                      '清除全部',
                      style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _primaryColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF7B61FF)),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Color(0xFF7B61FF)),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF7B61FF)),
      );
    }
    if (!_hasSearched) {
      return Column(
        children: [const SizedBox(height: 60), _buildFilterOptions()],
      );
    }
    if (_results.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 48,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 12),
                Text(
                  '没有找到相关消息',
                  style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _buildFilterOptions(),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        return _buildResultItem(_results[index]);
      },
    );
  }

  /// 高级筛选入口
  Widget _buildFilterOptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '高级筛选',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF999999),
            ),
          ),
          const SizedBox(height: 12),
          // 按昵称筛选
          _buildFilterRow(
            icon: Icons.person_outline_rounded,
            label: '按用户昵称',
            value: _nickname.isNotEmpty ? _nickname : '不限',
            onTap: () => _showNicknameInput(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF999999)),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(fontSize: 13, color: Color(0xFFBBBBBB)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFFCCCCCC)),
          ],
        ),
      ),
    );
  }

  void _showNicknameInput() {
    final controller = TextEditingController(text: _nickname);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('按用户昵称筛选'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入用户昵称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _nickname = controller.text.trim());
              Navigator.pop(ctx);
              _doSearch();
            },
            child: const Text('确定', style: TextStyle(color: Color(0xFF7B61FF))),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(MessageSearchItem item) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () {
          // 跳转到对应会话
          final contact = MessageItem(
            id: item.conversationID,
            name: item.partnerName,
            avatar: item.partnerAvatar,
            preview: item.content,
            time: _formatTime(item.timestamp),
            conversationID: item.conversationID,
          );
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => ChatPage(contact: contact)));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // 头像
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F5F5),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    item.partnerAvatar,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // 内容
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.partnerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ),
                        Text(
                          _formatTime(item.timestamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFBBBBBB),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF999999),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
