import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:binbird_exit_dialog/binbird_exit_dialog.dart';

void main() {
  group('RecommendedApp.parse', () {
    test('parses valid catalog entries and ignores invalid entries', () {
      final apps = RecommendedApp.parse({
        'apps': [
          {
            'name': 'Sample game',
            'desc': {'en': 'A sample description', 'vi': 'Mô tả mẫu'},
            'icon': 'https://example.com/icon.png',
            'url': 'https://play.google.com/store/apps/details?id=sample',
          },
          {
            'name': 'Unsafe link',
            'desc': 'Should not be trusted',
            'icon': 'http://example.com/icon.png',
            'url': 'https://play.google.com/store/apps/details?id=unsafe',
          },
        ],
      });

      expect(apps, hasLength(1));
      expect(apps.single.name, 'Sample game');
      expect(apps.single.description('vi'), 'Mô tả mẫu');
      expect(apps.single.description('ja'), 'A sample description');
      expect(apps.single.iconUrl.scheme, 'https');
      expect(apps.single.storeUrl.host, 'play.google.com');
    });

    test('rejects a catalog without any valid entries', () {
      expect(() => RecommendedApp.parse({'apps': []}), throwsFormatException);
    });
  });

  test('selects the platform-specific app catalog', () {
    expect(
      appCatalogUrlForPlatform(TargetPlatform.android).toString(),
      'https://binbird.net/apps-android.json',
    );
    expect(
      appCatalogUrlForPlatform(TargetPlatform.iOS).toString(),
      'https://binbird.net/apps-ios.json',
    );
  });

  test('exclude hides the current app', () {
    final json = {
      'apps': [
        for (final id in ['self', 'other'])
          {
            'name': id,
            'desc': 'd',
            'icon': 'https://example.com/i.png',
            'url': 'https://play.google.com/store/apps/details?id=$id',
          },
      ],
    };
    expect(RecommendedApp.parse(json, exclude: 'id=self').single.name, 'other');
  });
}
