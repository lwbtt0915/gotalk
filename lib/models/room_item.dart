class RoomItem {
  final String id;
  final String title;
  final String? tag;
  final String? subTag;
  final int viewerCount;
  final String? topBadge;
  final bool isGoldFrame;
  final bool isClassRoom;

  const RoomItem({
    required this.id,
    required this.title,
    this.tag,
    this.subTag,
    this.viewerCount = 0,
    this.topBadge,
    this.isGoldFrame = false,
    this.isClassRoom = false,
  });
}

const List<String> roomTabs = [
  '全部',
  '语言学习',
  '中文',
  'EN',
  'Game',
  'CPDD',
  '文化',
];

final List<RoomItem> sampleRooms = [
  const RoomItem(
    id: '1',
    title: '#音乐',
    tag: '音乐',
    viewerCount: 3200,
    topBadge: 'TOP.2',
  ),
  const RoomItem(
    id: '2',
    title: '#语言学习 VJ Teaching HSK1',
    tag: '语言学习',
    subTag: 'VJ Teaching HSK1',
    viewerCount: 1560,
    isClassRoom: true,
  ),
  const RoomItem(
    id: '3',
    title: '#中文',
    tag: '中文',
    viewerCount: 8900,
    topBadge: 'TOP.1',
    isGoldFrame: true,
  ),
  const RoomItem(
    id: '4',
    title: '#EN Free Talk',
    tag: 'EN',
    viewerCount: 2100,
    topBadge: 'TOP.3',
  ),
  const RoomItem(
    id: '5',
    title: '#Game 原神联机',
    tag: 'Game',
    viewerCount: 4500,
  ),
  const RoomItem(
    id: '6',
    title: '#文化 中国传统节日',
    tag: '文化',
    viewerCount: 890,
    isGoldFrame: true,
  ),
  const RoomItem(
    id: '7',
    title: '#CPDD 寻找语伴',
    tag: 'CPDD',
    viewerCount: 6700,
    topBadge: 'TOP.4',
  ),
  const RoomItem(
    id: '8',
    title: '#中文 日常对话练习',
    tag: '中文',
    viewerCount: 3400,
    isClassRoom: true,
  ),
  const RoomItem(
    id: '9',
    title: '#语言学习 French Beginners',
    tag: '语言学习',
    subTag: 'French A1',
    viewerCount: 1230,
  ),
  const RoomItem(
    id: '10',
    title: '#EN Topic Discussion',
    tag: 'EN',
    viewerCount: 2800,
  ),
];
