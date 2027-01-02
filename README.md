# binbird_exit_dialog

Hộp thoại xác nhận thoát app kèm danh sách game/app của BinBird.

```yaml
dependencies:
  binbird_exit_dialog:
    git:
      url: <git-url>
      ref: v1.0.0
```

```dart
// Prefetch khi mở Home (tuỳ chọn)
prefetchAppCatalog(exclude: 'com.my.app');

ExitDialogScope(
  enabled: Platform.isAndroid,
  config: ExitDialogConfig(
    excludeStoreUrlContaining: 'com.my.app',
    // Tuỳ chọn: thẻ mời đánh giá chính app này, hiện từ lần mở hộp thoại thứ 3
    // và ẩn hẳn sau khi người dùng đã bấm.
    rating: RatingPrompt(
      storeUrl: Uri.parse('https://play.google.com/store/apps/details?id=com.my.app'),
      title: tr('...'),
      body: tr('...'),
    ),
    strings: ExitDialogStrings(title: tr('...'), /* ... */),
  ),
  child: HomeScreen(),
)
```
