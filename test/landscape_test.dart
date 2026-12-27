import 'package:binbird_exit_dialog/binbird_exit_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Kiểm thử không có mạng nên hộp thoại luôn hiện phần báo lỗi tải, chỗ từng bị tràn.
  for (final size in const [Size(360, 740), Size(740, 360)]) {
    testWidgets('không tràn ở màn hình $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final result = showExitDialog(tester.element(find.byType(Scaffold)));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Exit'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });
  }
}
