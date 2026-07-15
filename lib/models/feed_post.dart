class FeedPost {
  final String userName;
  final String avatar;
  final String sourceLang;
  final String targetLang;
  final String text;
  final String? translation;
  final List<FeedImage> images;
  final String timeAgo;
  final int likeCount;
  final int commentCount;
  final List<String> likerAvatars;
  final List<FeedComment> comments;
  final bool isFriend;

  const FeedPost({
    required this.userName,
    required this.avatar,
    required this.sourceLang,
    required this.targetLang,
    required this.text,
    this.translation,
    required this.images,
    required this.timeAgo,
    required this.likeCount,
    required this.commentCount,
    required this.likerAvatars,
    required this.comments,
    required this.isFriend,
  });
}

class FeedImage {
  final String url;
  final String label;

  const FeedImage({required this.url, required this.label});
}

class FeedComment {
  final String userName;
  final String text;

  const FeedComment({required this.userName, required this.text});
}

// --- Sample friend posts (显示在“关注”tab，优先展示) ---
const List<FeedPost> friendPosts = [
  FeedPost(
    userName: '甜甜圈爱好者',
    avatar: '🍩',
    sourceLang: 'EN',
    targetLang: 'CN',
    text: 'i love Donuts! 🍩',
    translation: '我爱甜甜圈！🍩',
    images: [
      FeedImage(url: 'donut_box', label: '🍩🍩🍩'),
      FeedImage(url: 'donut_sprinkle', label: '🍩'),
      FeedImage(url: 'donut_choco', label: '🍩'),
    ],
    timeAgo: '11 分钟前',
    likeCount: 36,
    commentCount: 2,
    likerAvatars: ['😊', '😎', '🥰'],
    comments: [
      FeedComment(userName: '小明', text: 'hello 👋'),
      FeedComment(userName: '小红', text: 'hi 😊👋'),
    ],
    isFriend: true,
  ),
  FeedPost(
    userName: '旅行达人Leo',
    avatar: '✈️',
    sourceLang: 'CN',
    targetLang: 'EN',
    text: '今天去了海边，风景太美了！🌊☀️',
    images: [
      FeedImage(url: 'beach1', label: '🏖️'),
      FeedImage(url: 'beach2', label: '🌅'),
    ],
    timeAgo: '28 分钟前',
    likeCount: 52,
    commentCount: 5,
    likerAvatars: ['😍', '👍', '🎉'],
    comments: [
      FeedComment(userName: 'Amy', text: '好美啊！在哪里？'),
      FeedComment(userName: 'Leo', text: '在普吉岛~'),
    ],
    isFriend: true,
  ),
  FeedPost(
    userName: '美食博主Amy',
    avatar: '🍜',
    sourceLang: 'CN',
    targetLang: 'JP',
    text: '周末在家做了一顿大餐 🍳',
    images: [
      FeedImage(url: 'food1', label: '🍲'),
      FeedImage(url: 'food2', label: '🥘'),
      FeedImage(url: 'food3', label: '🍱'),
      FeedImage(url: 'food4', label: '🍣'),
    ],
    timeAgo: '1 小时前',
    likeCount: 128,
    commentCount: 15,
    likerAvatars: ['😋', '🤤', '👨‍🍳'],
    comments: [
      FeedComment(userName: '吃货小王', text: '求教程！'),
    ],
    isFriend: true,
  ),
];

// --- Sample stranger posts (显示在“推荐”tab) ---
const List<FeedPost> strangerPosts = [
  FeedPost(
    userName: 'LanguageLearner',
    avatar: '📚',
    sourceLang: 'EN',
    targetLang: 'CN',
    text: 'Just started learning Chinese! Any tips? 📖',
    images: [
      FeedImage(url: 'book', label: '📕'),
    ],
    timeAgo: '3 分钟前',
    likeCount: 8,
    commentCount: 3,
    likerAvatars: ['👋'],
    comments: [
      FeedComment(userName: '中文老师', text: '加油！从拼音开始~'),
    ],
    isFriend: false,
  ),
  FeedPost(
    userName: 'CoffeeLover',
    avatar: '☕',
    sourceLang: 'KR',
    targetLang: 'CN',
    text: '오늘의 커피 한 잔 ☕️',
    translation: '今天的一杯咖啡 ☕️',
    images: [
      FeedImage(url: 'coffee1', label: '☕'),
      FeedImage(url: 'coffee2', label: '🫘'),
      FeedImage(url: 'coffee3', label: '🥛'),
    ],
    timeAgo: '45 分钟前',
    likeCount: 24,
    commentCount: 1,
    likerAvatars: ['☕', '💕'],
    comments: [
      FeedComment(userName: '咖啡控', text: '看起来很好喝！'),
    ],
    isFriend: false,
  ),
  FeedPost(
    userName: 'GymRat99',
    avatar: '💪',
    sourceLang: 'EN',
    targetLang: 'ES',
    text: 'Leg day never ends! 🦵🔥',
    images: [
      FeedImage(url: 'gym1', label: '🏋️'),
      FeedImage(url: 'gym2', label: '💪'),
    ],
    timeAgo: '2 小时前',
    likeCount: 67,
    commentCount: 9,
    likerAvatars: ['🔥', '💯', '🏆'],
    comments: [],
    isFriend: false,
  ),
  FeedPost(
    userName: 'PetLover',
    avatar: '🐶',
    sourceLang: 'CN',
    targetLang: 'EN',
    text: '我家的狗狗今天满一岁了！🎂',
    images: [
      FeedImage(url: 'dog1', label: '🐕'),
      FeedImage(url: 'dog2', label: '🎂'),
    ],
    timeAgo: '3 小时前',
    likeCount: 203,
    commentCount: 28,
    likerAvatars: ['🐾', '❤️', '🥳'],
    comments: [
      FeedComment(userName: '爱狗人士', text: '太可爱了吧！'),
      FeedComment(userName: 'DogLover', text: 'So cute!! 🥰'),
    ],
    isFriend: false,
  ),
  FeedPost(
    userName: 'SunsetChaser',
    avatar: '🌇',
    sourceLang: 'EN',
    targetLang: 'CN',
    text: 'Golden hour in Santorini 🇬🇷✨',
    images: [
      FeedImage(url: 'sunset1', label: '🌅'),
      FeedImage(url: 'sunset2', label: '🌇'),
      FeedImage(url: 'sunset3', label: '🏛️'),
    ],
    timeAgo: '5 小时前',
    likeCount: 415,
    commentCount: 36,
    likerAvatars: ['✨', '💫', '🌟'],
    comments: [
      FeedComment(userName: 'TravelBug', text: 'Bucket list!!'),
      FeedComment(userName: '摄影达人', text: '用什么相机拍的？'),
    ],
    isFriend: false,
  ),
];
