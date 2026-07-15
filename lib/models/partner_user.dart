class PartnerUser {
  final String name;
  final String avatar;
  final String flag;
  final String location;
  final String sourceLang;
  final String targetLang;
  final String bio;

  const PartnerUser({
    required this.name,
    required this.avatar,
    required this.flag,
    required this.location,
    required this.sourceLang,
    required this.targetLang,
    required this.bio,
  });
}

const List<PartnerUser> samplePartners = [
  PartnerUser(
    name: 'yy',
    avatar: '😊',
    flag: '🇨🇳',
    location: '中国',
    sourceLang: 'CN',
    targetLang: 'EN',
    bio: '大家好，我是yy，希望认识大家',
  ),
  PartnerUser(
    name: 'S S 🔥',
    avatar: '😎',
    flag: '🇵🇰',
    location: '巴基斯坦',
    sourceLang: 'EN',
    targetLang: 'CN',
    bio: 'VENGANCE',
  ),
  PartnerUser(
    name: '🐫Maria🐫',
    avatar: '🐫',
    flag: '🇵🇭',
    location: '菲律宾',
    sourceLang: 'EN',
    targetLang: 'CN',
    bio: '🐫feel free to chat🐫scan!',
  ),
  PartnerUser(
    name: 'Minhh Anhh',
    avatar: '😄',
    flag: '🇻🇳',
    location: '越南',
    sourceLang: 'CN',
    targetLang: 'CN',
    bio: '大家好，我是Minhh Anhh，希望认识大家',
  ),
  PartnerUser(
    name: 'Lesley',
    avatar: '🙂',
    flag: '🇵🇰',
    location: '巴基斯坦',
    sourceLang: 'EN',
    targetLang: 'CN',
    bio: 'Hi, nice to meet you!',
  ),
];
