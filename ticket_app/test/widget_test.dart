import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_app/main.dart';

void main() {
  testWidgets('shows local auth page by default', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const YesterdayTicketApp());
    await tester.pumpAndSettle();

    expect(find.text('先登录，再进入你的票据馆'), findsOneWidget);
    expect(find.text('进入我的票据馆'), findsOneWidget);
  });

  testWidgets('restores saved local profile into home page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_language': 'zh',
      'local_user_profile':
          '{"email":"demo@example.com","nickname":"本地测试用户","createdAt":"2026-08-21T10:00:00.000"}',
    });

    await tester.pumpWidget(const YesterdayTicketApp());
    await tester.pumpAndSettle();

    expect(find.text('本地测试用户'), findsOneWidget);
    expect(find.text('退出登录'), findsOneWidget);
  });
}
