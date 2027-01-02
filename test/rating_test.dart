import 'package:binbird_exit_dialog/binbird_exit_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _config = ExitDialogConfig(
  rating: RatingPrompt(
    storeUrl: Uri.parse('https://play.google.com/store/apps/details?id=self'),
    title: 'Rate me',
    body: 'Rate on store',
  ),
);

Future<void> _open(WidgetTester tester) async {
  showExitDialog(tester.element(find.byType(Scaffold)), config: _config);
  await tester.pumpAndSettle();
  expect(find.text('Exit'), findsOneWidget);
}

Future<void> _close(WidgetTester tester) async {
  await tester.tap(find.text('Cancel'));
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(360, 740), Size(740, 360)]) {
    testWidgets('thẻ hiện từ lần thứ 3, không tràn ở $size', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final card = find.text(size.height < 480 ? 'Rate on store' : 'Rate me');
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      for (var i = 0; i < 2; i++) {
        await _open(tester);
        expect(card, findsNothing);
        await _close(tester);
      }
      await _open(tester);
      expect(card, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final opens in [true, false]) {
    testWidgets('bấm thẻ, mở cửa hàng ${opens ? 'được' : 'lỗi'}', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'binbird_exit_dialog.open_count': 5,
      });
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      final urls = <Object?>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'launch') urls.add((call.arguments as Map)['url']);
        return opens;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      await _open(tester);
      await tester.tap(find.text('Rate me'));
      await tester.pumpAndSettle();
      expect(urls, ['https://play.google.com/store/apps/details?id=self']);

      // Mở được thì ẩn ngay và ẩn luôn lần sau; lỗi thì giữ lại.
      final expected = opens ? findsNothing : findsOneWidget;
      expect(find.text('Rate me'), expected);
      await _close(tester);
      await _open(tester);
      expect(find.text('Rate me'), expected);
    });
  }
}
