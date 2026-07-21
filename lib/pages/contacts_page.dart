import 'package:flutter/material.dart';
import '../models/contact_item.dart';
import '../services/mock_service.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _letterKeys = {};
  String _currentLetter = '';

  // 联系人数据
  List<ContactItem> _contacts = [];
  Map<String, List<ContactItem>> _groupedContacts = {};
  List<String> _sortedLetters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    try {
      final response = await MockService().getContacts(pageSize: 200);
      _contacts = response.list;
    } catch (_) {
      _contacts = sampleContacts; // 降级使用本地数据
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
                    // 功能区块
                    SliverToBoxAdapter(child: _buildSectionList(topSections)),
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
      title: const Text(
        '通讯录',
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
            color: const Color(0xFF7B61FF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF7B61FF),
              size: 20,
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => _showSearchDialog(),
        borderRadius: BorderRadius.circular(8),
        child: const Row(
          children: [
            SizedBox(width: 12),
            Icon(Icons.search_rounded, color: Color(0xFFBBBBBB), size: 19),
            SizedBox(width: 8),
            Text(
              '搜索',
              style: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
            ),
          ],
        ),
      ),
    );
  }

  /// 弹出搜索框，调用搜索接口
  void _showSearchDialog() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SearchSheet(
        controller: controller,
        onSearch: (keyword) async {
          try {
            final response = await MockService().searchContacts(
              keyword: keyword,
              pageSize: 100,
            );
            setState(() {
              _contacts = response.list;
              _rebuildGroups();
            });
          } catch (_) {
            // 降级：本地过滤
            final kw = keyword.toLowerCase();
            setState(() {
              _contacts = sampleContacts.where((c) {
                return c.name.toLowerCase().contains(kw) ||
                    (c.remark?.toLowerCase().contains(kw) ?? false);
              }).toList();
              _rebuildGroups();
            });
          }
        },
        onClear: () {
          _loadContacts();
        },
      ),
    );
  }

  Widget _buildSectionList(List<ContactSection> sections) {
    return Column(children: sections.map((s) => _buildSectionRow(s)).toList());
  }

  Widget _buildSectionRow(ContactSection section) {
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
                color: section.iconBgColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(section.icon, style: const TextStyle(fontSize: 17)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                section.title,
                style: const TextStyle(fontSize: 15, color: Color(0xFF333333)),
              ),
            ),
            if (section.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4444),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  section.badge.toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(width: 4),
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
    return InkWell(
      onTap: () {},
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // 头像
            Stack(
              children: [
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
                if (contact.isOnline)
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CD964),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // 名字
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
                  if (contact.remark != null && contact.remark!.isNotEmpty)
                    Text(
                      contact.remark!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF999999),
                      ),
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
      '↑',
      'A',
      'B',
      'C',
      'D',
      'E',
      'F',
      'G',
      'H',
      'I',
      'J',
      'K',
      'L',
      'M',
      'N',
      'O',
      'P',
      'Q',
      'R',
      'S',
      'T',
      'U',
      'V',
      'W',
      'X',
      'Y',
      'Z',
      '#',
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

/// 通讯录搜索面板（底部弹出）
class _SearchSheet extends StatefulWidget {
  final TextEditingController controller;
  final Future<void> Function(String keyword) onSearch;
  final VoidCallback onClear;

  const _SearchSheet({
    required this.controller,
    required this.onSearch,
    required this.onClear,
  });

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 拖动指示条
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      style: const TextStyle(fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: '搜索用户名或昵称...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFBBBBBB),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: Color(0xFFBBBBBB),
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          widget.onSearch(value.trim());
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () {
                    widget.controller.clear();
                    widget.onClear();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    '取消',
                    style: TextStyle(color: Color(0xFF999999), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 快捷操作
          _buildQuickAction(
            Icons.search_rounded,
            '搜索: ${widget.controller.text.isNotEmpty ? widget.controller.text : "输入关键词后按回车"}',
            () {},
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF7B61FF)),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
            ),
          ],
        ),
      ),
    );
  }
}
