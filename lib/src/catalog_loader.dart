import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'recommended_app.dart';

/// URL catalog mặc định theo nền tảng.
Uri appCatalogUrlForPlatform(TargetPlatform platform) => Uri.parse(
  platform == TargetPlatform.iOS
      ? 'https://binbird.net/apps-ios.json'
      : 'https://binbird.net/apps-android.json',
);

final Map<String, Future<List<RecommendedApp>>> _cache = {};

/// Tải trước danh sách (gọi khi mở Home) để hộp thoại thoát hiện ngay.
/// Lỗi thì bỏ cache để lần sau tải lại.
Future<List<RecommendedApp>> prefetchAppCatalog({
  Uri? catalogUrl,
  String? exclude,
  bool refresh = false,
}) {
  final url = catalogUrl ?? appCatalogUrlForPlatform(defaultTargetPlatform);
  final key = '$url|${exclude ?? ''}';
  if (refresh) _cache.remove(key);
  final f = _cache[key] ??= _fetchApps(url, exclude);
  f.catchError((_) {
    if (identical(_cache[key], f)) _cache.remove(key);
    return <RecommendedApp>[];
  });
  return f;
}

Future<List<RecommendedApp>> _fetchApps(Uri url, String? exclude) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client
        .getUrl(url)
        .timeout(const Duration(seconds: 15));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'App catalog request failed: ${response.statusCode}',
        uri: url,
      );
    }
    final body = await utf8.decoder
        .bind(response)
        .join()
        .timeout(const Duration(seconds: 15));
    return RecommendedApp.parse(jsonDecode(body), exclude: exclude);
  } finally {
    client.close(force: true);
  }
}
