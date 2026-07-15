import 'package:flutter/material.dart';
import '../models/room_item.dart';

class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          _buildTopBar(),
          _buildTabBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                child: Column(
                  children: [
                    _buildBanner(),
                    const SizedBox(height: 14),
                    _buildRoomGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Text(
            '房间',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          const Spacer(),
          _topActionBtn(Icons.search_rounded),
          const SizedBox(width: 8),
          _topActionBtn(Icons.add_rounded),
        ],
      ),
    );
  }

  Widget _topActionBtn(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: const Color(0xFF666666), size: 20),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: roomTabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final selected = _selectedTab == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF7B61FF) : const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                roomTabs[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? Colors.white : const Color(0xFF777777),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE082), Color(0xFFFFCC80), Color(0xFFFFAB91)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFAB91).withAlpha(51),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative animal emojis
          const Positioned(
            left: 10,
            bottom: 8,
            child: Text('🐱', style: TextStyle(fontSize: 30)),
          ),
          Positioned(
            right: 50,
            top: 12,
            child: Transform.rotate(
              angle: -0.2,
              child: const Text('🐶', style: TextStyle(fontSize: 28)),
            ),
          ),
          const Positioned(
            right: 10,
            bottom: 10,
            child: Text('🐰', style: TextStyle(fontSize: 26)),
          ),
          // Text content
          Positioned(
            left: 50,
            top: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '超值上线',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '宠物通行证',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Right button
          Positioned(
            right: 14,
            top: 36,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(26),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  '去看看',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE65100),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomGrid() {
    return Column(
      children: List.generate(
        (sampleRooms.length / 2).ceil(),
        (rowIndex) {
          final i1 = rowIndex * 2;
          final i2 = i1 + 1;
          return Padding(
            padding: EdgeInsets.only(bottom: i2 < sampleRooms.length ? 10 : 0),
            child: Row(
              children: [
                Expanded(child: _buildRoomCard(sampleRooms[i1])),
                const SizedBox(width: 10),
                if (i2 < sampleRooms.length)
                  Expanded(child: _buildRoomCard(sampleRooms[i2]))
                else
                  const Spacer(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoomCard(RoomItem room) {
    // Determine card colors based on properties
    final List<Color> bgColors;
    if (room.isGoldFrame) {
      bgColors = const [Color(0xFFFFF8E1), Color(0xFFFFECB3)];
    } else if (room.isClassRoom) {
      bgColors = const [Color(0xFFE8F5E9), Color(0xFFC8E6C9)];
    } else {
      bgColors = const [Color(0xFFF3E5F5), Color(0xFFE1BEE7)];
    }

    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 195,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: room.isGoldFrame
              ? Border.all(color: const Color(0xFFFFC107), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative patterns
            Positioned(
              right: -10,
              top: -10,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  room.isClassRoom ? Icons.school_rounded : Icons.mic_rounded,
                  size: 80,
                  color: room.isGoldFrame
                      ? const Color(0xFFFFC107)
                      : room.isClassRoom
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF9C27B0),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: avatars + badge
                  Row(
                    children: [
                      _buildAvatarRow(room),
                      const Spacer(),
                      if (room.topBadge != null) _buildTopBadge(room.topBadge!),
                    ],
                  ),
                  const Spacer(),
                  // Tag label
                  if (room.tag != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(179),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${room.tag}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF555555),
                        ),
                      ),
                    ),
                  const SizedBox(height: 6),
                  // Title
                  Text(
                    room.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Bottom row: viewers + flags
                  Row(
                    children: [
                      const Icon(Icons.remove_red_eye_outlined, size: 12, color: Color(0xFF888888)),
                      const SizedBox(width: 3),
                      Text(
                        '${room.viewerCount}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
                      ),
                      const Spacer(),
                      if (room.tag == '语言学习' || room.tag == '中文' || room.tag == 'EN')
                        const Row(
                          children: [
                            Text('🇨🇳', style: TextStyle(fontSize: 12)),
                            SizedBox(width: 2),
                            Text('🇺🇸', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Class room label
            if (room.isClassRoom)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'CLASS',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarRow(RoomItem room) {
    // Simulated user avatars
    final avatarColors = room.isGoldFrame
        ? const [Color(0xFFFFCDD2), Color(0xFFF8BBD0), Color(0xFFE1BEE7)]
        : room.isClassRoom
            ? const [Color(0xFFC8E6C9), Color(0xFFB2DFDB), Color(0xFFB3E5FC)]
            : const [Color(0xFFE1BEE7), Color(0xFFD1C4E9), Color(0xFFBBDEFB)];

    return SizedBox(
      width: 52,
      height: 26,
      child: Stack(
        children: List.generate(
          3,
          (i) => Positioned(
            left: i * 16.0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: avatarColors[i],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person_rounded, color: Colors.white, size: 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6F00), Color(0xFFFF8F00)],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6F00).withAlpha(77),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}