import 'package:flutter/material.dart';
import '../models/contact_item.dart';
import '../services/mock_service.dart';

/// 发起群聊页面 —— 多选联系人创建群聊
class CreateGroupPage extends StatefulWidget {
  const CreateGroupPage({super.key});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _letterKeys = {};
  final Set<String> _selectedIds = {};
  String _currentLetter = '';

  // 联系人数据
  List<ContactItem> _contacts = [];
  Map<String, List<ContactItem>> _groupedContacts = {};
  List<String> _sortedLetters = [];
  bool _isLoading = true;

  bool get _hasSelection => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    try {
      final response = await MockService().getContacts(pageSize: 200);
      _contacts = response.list;
    } catch (_) {
      _contacts = sampleContacts;
    }
    _rebuildGroups();
    setState(() => _isLoading = false);
  }

  void _rebuildGroups() {
    _groupedContacts = {};
    for (final c in _contacts) {
      _groupedContacts.putIfAbsent(c.firstLetter, () => []).add(c);
    }
    _sortedLetters = _groupedContacts.keys.toList()
      ..sort((a, b) {
        if (a == '#') return 1;
        if (b == '#') return -1;
        return a.compareTo(b);
      });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _onDone() {
    if (!_hasSelection) return;
    final selected = _contacts.where((c) => _selectedIds.contains(c.id)).toList();
    final names = selected.map((c) => c.name).join('、');
    // TODO: 调用创建群聊接口
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已选择 $names，准备创建群聊')),
    );
    Navigator.pop(context);
  }

  void _jumpToLetter(String letter) {
    final key = _letterKeys[letter];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 200),
        alignment: 0.1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B61FF)),
            )
          : Stack(
              children: [
                CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // 搜索栏
                    SliverToBoxAdapter(child: _buildSearchBar()),
                    // 选择一个已有的群
                    SliverToBoxAdapter(child: _buildSectionHeader('选择一个已有的群')),
                    // 快捷选项
                    SliverToBoxAdapter(child: _buildQuickOptions()),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                    // 联系人列表（按字母分组）
                    ..._sortedLetters.map((letter) {
                      _letterKeys[letter] = GlobalKey();
                      return SliverToBoxAdapter(
                        key: _letterKeys[letter],
                        child: _buildLetterGroup(
                          letter,
                          _groupedContacts[letter]!,
                        ),
                      );
                    }),
                    const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  ],
                ),
                // 右侧字母索引
                Positioned(
                  right: 2,
                  top: 0,
                  bottom: 0,
                  child: _buildAlphabetIndex(),
                ),
              ],
            ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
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
      title: const Text(
        '发起群聊',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF333333),
        ),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: _hasSelection ? _onDone : null,
          child: Text(
            '完成${_hasSelection ? "(${_selectedIds.length})" : ""}',
            style: TextStyle(
              fontSize: 14,
              color: _hasSelection
                  ? const Color(0xFF7B61FF)
                  : const Color(0xFFCCCCCC),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        children: [
          SizedBox(width: 10),
          Icon(Icons.search_rounded, color: Color(0xFFBBBBBB), size: 18),
          SizedBox(width: 6),
          Text(
            '搜索',
            style: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      color: const Color(0xFFF5F7FA),
      width: double.infinity,
      child: Text(
        title,
        style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
      ),
    );
  }

  Widget _buildQuickOptions() {
    const options = [
      _QuickOption(icon: Icons.group_add_rounded, title: '创建新群聊'),
      _QuickOption(icon: Icons.qr_code_scanner_rounded, title: '面对面建群'),
      _QuickOption(icon: Icons.people_alt_rounded, title: '选择群聊中的朋友'),
    ];

    return Column(
      children: options.map((opt) => _buildQuickOptionRow(opt)).toList(),
    );
  }

  Widget _buildQuickOptionRow(_QuickOption option) {
    return InkWell(
      onTap: () {},
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF7B61FF).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                option.icon,
                size: 18,
                color: const Color(0xFF7B61FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option.title,
                style: const TextStyle(fontSize: 15, color: Color(0xFF333333)),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFCCCCCC),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLetterGroup(String letter, List<ContactItem> contacts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          color: const Color(0xFFF5F7FA),
          width: double.infinity,
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF999999),
            ),
          ),
        ),
        ...contacts.map((c) => _buildContactRow(c)),
      ],
    );
  }

  Widget _buildContactRow(ContactItem contact) {
    final isSelected = _selectedIds.contains(contact.id);

    return InkWell(
      onTap: () => _toggleSelection(contact.id),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // 选择圆圈
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? const Color(0xFF4CD964) : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4CD964)
                      : const Color(0xFFDDDDDD),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            // 头像
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _avatarColor(contact.name),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  contact.avatar.length <= 2
                      ? contact.avatar
                      : contact.avatar.substring(0, 1),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 名字 + 电话
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF333333),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (contact.phone != null && contact.phone!.isNotEmpty)
                    Text(
                      contact.phone!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFBBBBBB),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFF7B61FF),
      Color(0xFFFFB74D),
      Color(0xFF4FC3F7),
      Color(0xFFE57373),
      Color(0xFF81C784),
      Color(0xFFFF8A65),
      Color(0xFF4DD0C8),
      Color(0xFFBA68C8),
      Color(0xFFFFD54F),
      Color(0xFF90A4AE),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  Widget _buildAlphabetIndex() {
    const letters = [
      '↑', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I',
      'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S',
      'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '#',
    ];
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        final renderBox = context.findRenderObject() as RenderBox?;
        if (renderBox == null) return;
        final h = renderBox.size.height - 100;
        final idx = ((details.localPosition.dy - 50) / (h / letters.length))
            .round()
            .clamp(0, letters.length - 1);
        final letter = letters[idx];
        if (letter != _currentLetter) {
          _currentLetter = letter;
          if (letter == '↑') {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          } else {
            _jumpToLetter(letter);
          }
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: letters.map((l) {
          return SizedBox(
            height: 16,
            child: Text(
              l,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: l == _currentLetter
                    ? const Color(0xFF7B61FF)
                    : const Color(0xFF999999),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QuickOption {
  final IconData icon;
  final String title;
  const _QuickOption({required this.icon, required this.title});
}
