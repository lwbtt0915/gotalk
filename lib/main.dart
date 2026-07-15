import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'pages/register_page.dart';
import 'pages/rooms_page.dart';
import 'pages/language_partner_page.dart';
import 'pages/moments_page.dart';
import 'pages/messages_page.dart';
import 'pages/contacts_page.dart';
import 'pages/profile_page.dart';

void main() {
  runApp(const GoTalkApp());
}

class GoTalkApp extends StatelessWidget {
  const GoTalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoTalk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7B61FF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const SplashShell(),
    );
  }
}

/// 启动壳：先展示 SplashPage，3 秒后自动跳转到 RegisterPage
class SplashShell extends StatefulWidget {
  const SplashShell({super.key});

  @override
  State<SplashShell> createState() => _SplashShellState();
}

class _SplashShellState extends State<SplashShell> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const RegisterPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SplashPage();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    MessagesPage(),
    ContactsPage(),
    LanguagePartnerPage(),
    MomentsPage(),
    RoomsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF7B61FF),
        unselectedItemColor: const Color(0xFFBBBBBB),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        backgroundColor: Colors.white,
        elevation: 8,
        items: [
          const BottomNavigationBarItem(
            icon: Badge(
              label: Text(
                '8',
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
              child: Icon(Icons.chat_bubble_outline_rounded),
            ),
            activeIcon: Badge(
              label: Text(
                '8',
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
              child: Icon(Icons.chat_bubble_rounded),
            ),
            label: '消息',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.contacts_outlined),
            activeIcon: Icon(Icons.contacts_rounded),
            label: '通讯录',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.people_outline_rounded),
            activeIcon: Icon(Icons.people_rounded),
            label: '语伴',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: '动态',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.meeting_room_outlined),
            activeIcon: Icon(Icons.meeting_room_rounded),
            label: '房间',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
