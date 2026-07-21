import 'package:flutter/material.dart';
import '../main.dart';
import '../models/user_info.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/openim_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  int _inputType = 0;
  bool _obscure = true;
  bool _isLoading = false;

  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final Color _primaryColor = const Color(0xFF7B61FF);

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─── 验证逻辑 ───

  bool _isPhoneValid(String v) => RegExp(r'^\d{11}$').hasMatch(v);
  bool _isEmailValid(String v) =>
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(v);
  bool _isPasswordValid(String v) {
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(v);
    final hasDigit = RegExp(r'\d').hasMatch(v);
    final hasSpecial = RegExp(
      r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;\/`~]',
    ).hasMatch(v);
    return hasLetter && hasDigit && hasSpecial && v.length >= 6;
  }

  Future<void> _handleSubmit() async {
    final acc = _accountController.text.trim();
    if (acc.isEmpty) {
      _showError('请输入${_inputType == 0 ? "手机号" : "邮箱"}');
      return;
    }
    if (_inputType == 0 && !_isPhoneValid(acc)) {
      _showError('请输入正确的11位手机号');
      return;
    }
    if (_inputType == 1 && !_isEmailValid(acc)) {
      _showError('请输入正确的邮箱格式');
      return;
    }
    final pwd = _passwordController.text;
    if (pwd.isEmpty) {
      _showError('请输入密码');
      return;
    }
    if (!_isPasswordValid(pwd)) {
      _showError('密码需包含英文字母、数字和特殊符号');
      return;
    }

    // 开始请求
    setState(() => _isLoading = true);

    String? imToken;
    UserInfo userInfo;

    try {
      final result = await ApiService().login(account: acc, password: pwd);
      userInfo = result.userInfo;
      imToken = result.imToken;
    } catch (_) {
      // 接口不可用时，使用模拟数据默认登录成功
      userInfo = UserInfo(
        id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
        nickname: acc,
        phone: _inputType == 0 ? acc : null,
        email: _inputType == 1 ? acc : null,
        avatar: null,
        level: 1,
        createdAt: DateTime.now(),
      );
      imToken = 'mock_im_token_${DateTime.now().millisecondsSinceEpoch}';
    }

    // 缓存登录凭证
    await AuthService().saveLogin(
      authToken: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      userInfo: userInfo,
      imToken: imToken,
    );

    // 登录 OpenIM
    if (OpenIMService().isInitialized && imToken != null) {
      try {
        await OpenIMService().login(userID: userInfo.id, token: imToken);
      } catch (_) {
        // OpenIM 登录失败不阻塞主流程
      }
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red[400]),
    );
  }

  // ─── UI ───

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 40),
              _buildLogo(),
              const SizedBox(height: 20),
              const Text(
                'Login',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 28),
              _buildInputTypeTabs(),
              const SizedBox(height: 26),
              _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: _primaryColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withAlpha(77),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.chat_bubble_rounded,
        color: Colors.white,
        size: 38,
      ),
    );
  }

  Widget _buildInputTypeTabs() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(child: _typeTab(0, '手机号')),
          Expanded(child: _typeTab(1, '邮箱')),
        ],
      ),
    );
  }

  Widget _typeTab(int i, String t) {
    final sel = _inputType == i;
    return GestureDetector(
      onTap: () => setState(() => _inputType = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: sel ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
          boxShadow: sel
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            t,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: sel ? _primaryColor : const Color(0xFF999999),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_inputType == 0) ...[
          _buildCountrySelector(),
          const SizedBox(height: 16),
        ],
        _buildAccountField(),
        const SizedBox(height: 16),
        _buildPasswordField(),
        const SizedBox(height: 28),
        _buildSubmitButton(),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildCountrySelector() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(Icons.public_rounded, color: Color(0xFF999999), size: 20),
          SizedBox(width: 10),
          Text(
            '+86',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          SizedBox(width: 6),
          Text(
            '+86 中国',
            style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
          ),
          Spacer(),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFFCCCCCC),
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountField() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            _inputType == 0
                ? Icons.phone_android_rounded
                : Icons.email_outlined,
            color: const Color(0xFF999999),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _accountController,
              keyboardType: _inputType == 0
                  ? TextInputType.phone
                  : TextInputType.emailAddress,
              style: const TextStyle(fontSize: 15, color: Color(0xFF333333)),
              decoration: InputDecoration(
                hintText: _inputType == 0 ? '请输入手机号码' : '请输入邮箱地址',
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFFBBBBBB),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(
            Icons.lock_outline_rounded,
            color: Color(0xFF999999),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _passwordController,
              obscureText: _obscure,
              style: const TextStyle(fontSize: 15, color: Color(0xFF333333)),
              decoration: const InputDecoration(
                hintText: '请输入密码',
                hintStyle: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              _obscure
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: const Color(0xFFCCCCCC),
              size: 20,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          disabledBackgroundColor: _primaryColor.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                '注册/登录',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
