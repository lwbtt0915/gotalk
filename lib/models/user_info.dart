class UserInfo {
  final String id;
  final String nickname;
  final String? avatar;
  final String? phone;
  final String? email;
  final int? gender; // 0=未设置, 1=男, 2=女
  final String? birthday;
  final String? signature;
  final int? level;
  final DateTime? createdAt;

  const UserInfo({
    required this.id,
    required this.nickname,
    this.avatar,
    this.phone,
    this.email,
    this.gender,
    this.birthday,
    this.signature,
    this.level,
    this.createdAt,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      gender: json['gender'] as int?,
      birthday: json['birthday']?.toString(),
      signature: json['signature']?.toString(),
      level: json['level'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'avatar': avatar,
      'phone': phone,
      'email': email,
      'gender': gender,
      'birthday': birthday,
      'signature': signature,
      'level': level,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
