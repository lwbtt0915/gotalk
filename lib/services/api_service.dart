import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_info.dart';

class ApiService {
  // TODO: 上线前替换为正式服务器地址
  // Android 模拟器中 10.0.2.2 等同宿主机 localhost
  static const String _baseUrl = 'http://localhost:8080';

  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  /// 登录 / 注册接口
  /// [account] 可以是手机号或邮箱
  /// [password] 密码
  /// 返回 `(UserInfo, String authToken)`
  Future<({UserInfo userInfo, String authToken})> login({
    required String account,
    required String password,
  }) async {
    // 自动判断是手机号还是邮箱
    final isPhone = RegExp(r'^\d{11}$').hasMatch(account);
    final body = <String, String>{'password': password};
    if (isPhone) {
      body['phone'] = account;
    } else {
      body['email'] = account;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/gotalk/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // 提取 userInfo
      final userInfoJson = data['userInfo'] as Map<String, dynamic>?;
      if (userInfoJson == null) {
        throw ApiException(400, '返回数据缺少 userInfo');
      }

      // 提取 authToken
      final authToken = data['authToken']?.toString() ?? '';
      if (authToken.isEmpty) {
        throw ApiException(400, '返回数据缺少 authToken');
      }

      return (userInfo: UserInfo.fromJson(userInfoJson), authToken: authToken);
    } else {
      String message;
      try {
        final errorBody = jsonDecode(response.body);
        message = errorBody['message']?.toString() ?? '登录失败';
      } catch (_) {
        message = '登录失败 (${response.statusCode})';
      }
      throw ApiException(response.statusCode, message);
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
