import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_info.dart';

class AuthService {
  static const _keyToken = 'auth_token';
  static const _keyImToken = 'im_token';
  static const _keyUserInfo = 'user_info';

  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;
  AuthService._();

  /// 缓存登录信息（包含 IM token）
  Future<void> saveLogin({
    required String authToken,
    required UserInfo userInfo,
    String? imToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, authToken);
    await prefs.setString(_keyUserInfo, jsonEncode(userInfo.toJson()));
    if (imToken != null && imToken.isNotEmpty) {
      await prefs.setString(_keyImToken, imToken);
    }
  }

  /// 获取缓存的 authToken
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// 获取缓存的 IM Token（OpenIM 登录用）
  Future<String?> getImToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyImToken);
  }

  /// 获取缓存的用户信息
  Future<UserInfo?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyUserInfo);
    if (json == null) return null;
    try {
      return UserInfo.fromJson(jsonDecode(json));
    } catch (_) {
      return null;
    }
  }

  /// 是否已登录
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// 清除登录状态（退出登录）
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyImToken);
    await prefs.remove(_keyUserInfo);
  }
}
