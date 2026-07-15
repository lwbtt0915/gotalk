import 'package:flutter/material.dart';
import '../models/feed_post.dart';

class MomentsPage extends StatefulWidget {
  const MomentsPage({super.key});

  @override
  State<MomentsPage> createState() => _MomentsPageState();
}

class _MomentsPageState extends State<MomentsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFeedList(friendPosts),
                _buildFeedList(strangerPosts),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        '动态',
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
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Color(0xFF333333)),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFF333333)),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFF7B61FF),
        unselectedLabelColor: const Color(0xFF999999),
        indicatorColor: const Color(0xFF7B61FF),
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
        tabs: const [
          Tab(text: '关注'),
          Tab(text: '发现'),
        ],
      ),
    );
  }

  Widget _buildFeedList(List<FeedPost> posts) {
    if (posts.isEmpty) {
      return const Center(
        child: Text('暂无动态', style: TextStyle(color: Color(0xFF999999), fontSize: 14)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: posts.length,
      itemBuilder: (_, i) => _buildPostCard(posts[i]),
    );
  }

  Widget _buildPostCard(FeedPost post) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- Header: avatar + name + language badge --
          _buildPostHeader(post),
          const SizedBox(height: 10),
          // -- Text content --
          _buildPostText(post),
          if (post.images.isNotEmpty) ...[
            const SizedBox(height: 10),
            // -- Image collage --
            _buildImageGrid(post.images),
          ],
          const SizedBox(height: 10),
          // -- Time + actions --
          _buildPostFooter(post),
          // -- Comments preview --
          if (post.comments.isNotEmpty) _buildComments(post.comments),
        ],
      ),
    );
  }

  Widget _buildPostHeader(FeedPost post) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFF0EEFF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(post.avatar, style: const TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 10),
        // Name + badge
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  post.userName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _langBadge(post.sourceLang, post.targetLang),
            ],
          ),
        ),
        // Friend badge
        if (post.isFriend)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF7B61FF).withAlpha(26),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              '已关注',
              style: TextStyle(fontSize: 11, color: Color(0xFF7B61FF), fontWeight: FontWeight.w500),
            ),
          ),
      ],
    );
  }

  Widget _langBadge(String from, String to) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF4DD0C8).withAlpha(31),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$from ⇄ $to',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4DD0C8),
        ),
      ),
    );
  }

  Widget _buildPostText(FeedPost post) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          post.text,
          style: const TextStyle(fontSize: 15, color: Color(0xFF333333), height: 1.5),
        ),
        if (post.translation != null) ...[
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () {},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  post.translation!,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
                ),
                const SizedBox(width: 4),
                const Text(
                  '查看翻译',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7B61FF)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// 图片排版：1 张全宽，2 张并排，3 张左大右二，≥4 张 2×2 网格
  Widget _buildImageGrid(List<FeedImage> images) {
    final count = images.length;
    if (count == 0) return const SizedBox.shrink();

    if (count == 1) {
      return _buildImageTile(images[0], height: 200, radius: 10);
    }

    if (count == 2) {
      return Row(
        children: [
          Expanded(child: _buildImageTile(images[0], height: 160, radius: 8)),
          const SizedBox(width: 4),
          Expanded(child: _buildImageTile(images[1], height: 160, radius: 8)),
        ],
      );
    }

    if (count == 3) {
      return SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildImageTile(images[0], height: 220, radius: 8),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Expanded(child: _buildImageTile(images[1], radius: 8)),
                  const SizedBox(height: 4),
                  Expanded(child: _buildImageTile(images[2], radius: 8)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4+ images: 2-column grid
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        childAspectRatio: 1.2,
      ),
      itemCount: count > 4 ? 4 : count,
      itemBuilder: (ctx, i) {
        if (i == 3 && count > 4) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _buildImageTile(images[3], radius: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(102),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+${count - 4}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        }
        return _buildImageTile(images[i], radius: 8);
      },
    );
  }

  Widget _buildImageTile(FeedImage img, {double? height, double radius = 8}) {
    // 用渐变色块 + emoji 模拟图片
    final List<Color> colors;
    switch (img.label) {
      case '🍩':
      case '🍩🍩🍩':
        colors = const [Color(0xFFFFE0B2), Color(0xFFFFCC80)];
        break;
      case '🏖️':
      case '🌅':
      case '🏛️':
        colors = const [Color(0xFFFFF9C4), Color(0xFFFFE082)];
        break;
      case '☕':
      case '🫘':
      case '🥛':
        colors = const [Color(0xFFD7CCC8), Color(0xFFBCAAA4)];
        break;
      case '🍲':
      case '🥘':
      case '🍱':
      case '🍣':
        colors = const [Color(0xFFFFCCBC), Color(0xFFFFAB91)];
        break;
      default:
        colors = const [Color(0xFFE0E0E0), Color(0xFFBDBDBD)];
    }

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(img.label, style: const TextStyle(fontSize: 32)),
      ),
    );
  }

  Widget _buildPostFooter(FeedPost post) {
    return Row(
      children: [
        // Liker avatars
        if (post.likerAvatars.isNotEmpty) ...[
          SizedBox(
            width: post.likerAvatars.length * 18.0 + 4,
            height: 20,
            child: Stack(
              children: List.generate(
                post.likerAvatars.length.clamp(0, 3),
                (i) => Positioned(
                  left: i * 14.0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(post.likerAvatars[i], style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        Text(
          '${post.likeCount} 点赞',
          style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
        ),
        const SizedBox(width: 12),
        const Text('·', style: TextStyle(color: Color(0xFFCCCCCC))),
        const SizedBox(width: 12),
        Text(
          '${post.commentCount} 评论',
          style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
        ),
        const Spacer(),
        Text(
          post.timeAgo,
          style: const TextStyle(fontSize: 12, color: Color(0xFFBBBBBB)),
        ),
      ],
    );
  }

  Widget _buildComments(List<FeedComment> comments) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: comments.map((c) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
                children: [
                  TextSpan(
                    text: '${c.userName}：',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF555555)),
                  ),
                  TextSpan(text: c.text),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}