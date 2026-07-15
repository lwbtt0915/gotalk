import 'package:flutter_test/flutter_test.dart';
import 'package:gotalk/main.dart';

void main() {
  testWidgets('Login page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GoTalkApp());

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.text('邮箱'), findsOneWidget);
    expect(find.text('注册/登录'), findsOneWidget);
  });
}
