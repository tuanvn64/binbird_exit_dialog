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
    strings: ExitDialogStrings(title: tr('...'), /* ... */),
  ),
  child: HomeScreen(),
)
```
