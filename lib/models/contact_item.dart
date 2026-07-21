import 'package:flutter/material.dart';

class ContactItem {
  final String id;
  final String name;
  final String avatar; // emoji 或首字母
  final String? avatarUrl; // 网络头像
  final String? remark; // 备注
  final String? tag; // 标签
  final String? phone;
  final bool isOnline;
  final String firstLetter; // 首字母 A-Z, #

  const ContactItem({
    required this.id,
    required this.name,
    required this.avatar,
    this.avatarUrl,
    this.remark,
    this.tag,
    this.phone,
    this.isOnline = false,
    required this.firstLetter,
  });

  factory ContactItem.fromJson(Map<String, dynamic> json) {
    return ContactItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
      remark: json['remark']?.toString(),
      tag: json['tag']?.toString(),
      phone: json['phone']?.toString(),
      isOnline: json['isOnline'] as bool? ?? false,
      firstLetter: json['firstLetter']?.toString() ?? '#',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'avatarUrl': avatarUrl,
    'remark': remark,
    'tag': tag,
    'phone': phone,
    'isOnline': isOnline,
    'firstLetter': firstLetter,
  };
}

/// 通讯录列表响应
class ContactListResponse {
  final List<ContactItem> list;
  final int total;
  final int page;
  final int pageSize;

  const ContactListResponse({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory ContactListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final rawList = data['list'] as List<dynamic>? ?? [];
    return ContactListResponse(
      list: rawList
          .map((e) => ContactItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: data['total'] as int? ?? 0,
      page: data['page'] as int? ?? 1,
      pageSize: data['pageSize'] as int? ?? 50,
    );
  }
}

/// 功能入口（新的朋友、群聊等）
class ContactSection {
  final String icon;
  final String title;
  final Color iconBgColor;
  final int? badge; // 红点数字

  const ContactSection({
    required this.icon,
    required this.title,
    required this.iconBgColor,
    this.badge,
  });
}

// ========== 功能区块 ==========
const List<ContactSection> topSections = [
  ContactSection(icon: '👤', title: '新的朋友', iconBgColor: Color(0xFFFFB74D)),
  ContactSection(icon: '💬', title: '仅聊天的朋友', iconBgColor: Color(0xFF81C784)),
  ContactSection(icon: '👥', title: '群聊', iconBgColor: Color(0xFF4FC3F7)),
];

// ========== 示例联系人（按首字母分组） ==========
final List<ContactItem> sampleContacts = [
  // A
  const ContactItem(
    id: 'c01',
    name: 'AAA龙诚图文',
    avatar: '龙',
    firstLetter: 'A',
    isOnline: true,
  ),
  const ContactItem(
    id: 'c02',
    name: 'AAA尊享全屋定制',
    avatar: '尊',
    firstLetter: 'A',
  ),
  const ContactItem(
    id: 'c03',
    name: 'AAA左右家居小娟',
    avatar: '左',
    firstLetter: 'A',
    isOnline: true,
  ),
  const ContactItem(
    id: 'c04',
    name: 'Alex',
    avatar: 'A',
    avatarUrl: null,
    firstLetter: 'A',
  ),
  const ContactItem(
    id: 'c05',
    name: 'Anna 安娜',
    avatar: '安',
    firstLetter: 'A',
    isOnline: true,
  ),
  // B
  const ContactItem(id: 'c06', name: 'Bob 鲍勃', avatar: 'B', firstLetter: 'B'),
  const ContactItem(
    id: 'c07',
    name: '白云飘飘',
    avatar: '白',
    firstLetter: 'B',
    isOnline: true,
  ),
  const ContactItem(id: 'c08', name: 'Benjamin', avatar: 'B', firstLetter: 'B'),
  // C
  const ContactItem(
    id: 'c09',
    name: '陈小明',
    avatar: '陈',
    firstLetter: 'C',
    isOnline: true,
  ),
  const ContactItem(id: 'c10', name: 'Chris', avatar: 'C', firstLetter: 'C'),
  const ContactItem(
    id: 'c11',
    name: 'Catherine',
    avatar: 'C',
    firstLetter: 'C',
    isOnline: true,
  ),
  // D
  const ContactItem(
    id: 'c12',
    name: 'David',
    avatar: 'D',
    firstLetter: 'D',
    isOnline: true,
  ),
  const ContactItem(id: 'c13', name: '东哥', avatar: '东', firstLetter: 'D'),
  // F
  const ContactItem(id: 'c14', name: 'Frank', avatar: 'F', firstLetter: 'F'),
  const ContactItem(
    id: 'c15',
    name: '风清扬',
    avatar: '风',
    firstLetter: 'F',
    isOnline: true,
  ),
  // H
  const ContactItem(id: 'c16', name: 'Henry', avatar: 'H', firstLetter: 'H'),
  const ContactItem(
    id: 'c17',
    name: '黄老师',
    avatar: '黄',
    firstLetter: 'H',
    isOnline: true,
  ),
  // J
  const ContactItem(
    id: 'c18',
    name: 'Jack',
    avatar: 'J',
    firstLetter: 'J',
    isOnline: true,
  ),
  const ContactItem(id: 'c19', name: '蒋工', avatar: '蒋', firstLetter: 'J'),
  // L
  const ContactItem(
    id: 'c20',
    name: 'Linda',
    avatar: 'L',
    firstLetter: 'L',
    isOnline: true,
  ),
  const ContactItem(id: 'c21', name: '刘总', avatar: '刘', firstLetter: 'L'),
  const ContactItem(id: 'c22', name: 'Lucas', avatar: 'L', firstLetter: 'L'),
  // M
  const ContactItem(
    id: 'c23',
    name: 'Mike',
    avatar: 'M',
    firstLetter: 'M',
    isOnline: true,
  ),
  const ContactItem(id: 'c24', name: '美丽心情', avatar: '美', firstLetter: 'M'),
  // S
  const ContactItem(id: 'c25', name: 'Steven', avatar: 'S', firstLetter: 'S'),
  const ContactItem(
    id: 'c26',
    name: 'Sunny 晴天',
    avatar: '晴',
    firstLetter: 'S',
    isOnline: true,
  ),
  // W
  const ContactItem(
    id: 'c27',
    name: '王经理',
    avatar: '王',
    firstLetter: 'W',
    isOnline: true,
  ),
  const ContactItem(id: 'c28', name: 'William', avatar: 'W', firstLetter: 'W'),
  // X
  const ContactItem(id: 'c29', name: '小王子', avatar: '小', firstLetter: 'X'),
  const ContactItem(
    id: 'c30',
    name: '徐老师',
    avatar: '徐',
    firstLetter: 'X',
    isOnline: true,
  ),
  // Y
  const ContactItem(
    id: 'c31',
    name: 'Yuki',
    avatar: 'Y',
    firstLetter: 'Y',
    isOnline: true,
  ),
  const ContactItem(id: 'c32', name: '杨帆', avatar: '杨', firstLetter: 'Y'),
  // Z
  const ContactItem(
    id: 'c33',
    name: '张伟',
    avatar: '张',
    firstLetter: 'Z',
    isOnline: true,
  ),
  const ContactItem(id: 'c34', name: 'Zoe', avatar: 'Z', firstLetter: 'Z'),
  // #
  const ContactItem(id: 'c35', name: '186客服中心', avatar: '客', firstLetter: '#'),
  const ContactItem(id: 'c36', name: '95588工行', avatar: '工', firstLetter: '#'),
];
