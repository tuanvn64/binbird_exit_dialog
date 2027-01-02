import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'catalog_loader.dart';
import 'rating_prompt.dart';
import 'recommended_app.dart';

/// Chuỗi hiển thị; mặc định tiếng Anh, app truyền bản dịch của mình vào.
class ExitDialogStrings {
  const ExitDialogStrings({
    this.title = 'Before you go...',
    this.subtitle = 'Discover more games and apps from us',
    this.brandLabel = 'BINBIRD • GAMES & APPS',
    this.cancel = 'Cancel',
    this.exit = 'Exit',
    this.linkError = "Couldn't open the link",
    this.loadError = 'Could not load the list. Try again when online.',
    this.retry = 'Retry',
  });

  final String title, subtitle, brandLabel, cancel, exit;
  final String linkError, loadError, retry;
}

class ExitDialogConfig {
  const ExitDialogConfig({
    this.catalogUrl,
    this.excludeStoreUrlContaining,
    this.languageCode,
    this.strings = const ExitDialogStrings(),
    this.gradient = const [Color(0xFF6754E8), Color(0xFFB05DDE)],
    this.headerIcon = Icons.auto_awesome_rounded,
    this.rating,
  });

  /// Mặc định: catalog binbird.net theo nền tảng.
  final Uri? catalogUrl;

  /// Ẩn app có link store chứa chuỗi này (thường là package name của chính app).
  final String? excludeStoreUrlContaining;

  /// Mặc định lấy từ Locale của app.
  final String? languageCode;
  final ExitDialogStrings strings;
  final List<Color> gradient;
  final IconData headerIcon;

  /// Thẻ mời đánh giá chính app đang chạy; null thì không hiện.
  final RatingPrompt? rating;
}

/// Trả về true nếu người dùng chọn Thoát.
Future<bool> showExitDialog(
  BuildContext context, {
  ExitDialogConfig config = const ExitDialogConfig(),
}) async {
  // Đọc trước khi mở để thẻ không hiện trễ làm xô lệch danh sách.
  final rating = config.rating;
  final showRating = rating != null && await shouldShowRating(rating);
  if (!context.mounted) return false;
  final exit = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _ExitConfirmationDialog(config: config, showRating: showRating),
  );
  return exit == true;
}

class _ExitConfirmationDialog extends StatefulWidget {
  const _ExitConfirmationDialog({
    required this.config,
    required this.showRating,
  });

  final ExitDialogConfig config;
  final bool showRating;

  @override
  State<_ExitConfirmationDialog> createState() =>
      _ExitConfirmationDialogState();
}

class _ExitConfirmationDialogState extends State<_ExitConfirmationDialog> {
  late Future<List<RecommendedApp>> _apps;
  late bool _showRating = widget.showRating;

  @override
  void initState() {
    super.initState();
    _apps = _load();
  }

  Future<List<RecommendedApp>> _load({bool refresh = false}) =>
      prefetchAppCatalog(
        catalogUrl: widget.config.catalogUrl,
        exclude: widget.config.excludeStoreUrlContaining,
        refresh: refresh,
      );

  void _retry() {
    setState(() => _apps = _load(refresh: true));
  }

  Future<bool> _open(Uri url) async {
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // Báo lỗi chung bên dưới.
    }
    if (!opened && mounted) _showLinkError(context, widget.config.strings);
    return opened;
  }

  Future<void> _rate(RatingPrompt rating) async {
    if (!await _open(rating.storeUrl)) return;
    await markRatingOpened();
    if (mounted) setState(() => _showRating = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final height = MediaQuery.sizeOf(context).height;
    // Điện thoại nằm ngang: thu gọn phần đầu để còn chỗ cho danh sách.
    final compact = height < 480;
    final s = widget.config.strings;
    final lang =
        widget.config.languageCode ??
        Localizations.localeOf(context).languageCode;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 460,
        height: compact
            ? height - 48
            : (height * 0.75).clamp(280, 620).toDouble(),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: 22, vertical: 8)
                  : const EdgeInsets.fromLTRB(22, 22, 22, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.config.gradient,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: compact ? 40 : 48,
                    height: compact ? 40 : 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      widget.config.headerIcon,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: text.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.subtitle,
                          style: text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.config.rating case final rating? when _showRating)
              Padding(
                padding: EdgeInsets.fromLTRB(16, compact ? 8 : 14, 16, 0),
                child: RatingCard(
                  prompt: rating,
                  compact: compact,
                  onTap: () => _rate(rating),
                ),
              ),
            if (compact)
              const SizedBox(height: 10)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 17, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.brandLabel,
                        style: text.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.swipe_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            Expanded(
              child: FutureBuilder<List<RecommendedApp>>(
                future: _apps,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _CatalogError(strings: s, onRetry: _retry);
                  }
                  final apps = snapshot.data!;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                    itemCount: apps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 9),
                    itemBuilder: (context, index) => _AppCard(
                      app: apps[index],
                      lang: lang,
                      onTap: () => _open(apps[index].storeUrl),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(16, 8, 16, 10)
                  : const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(s.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: Text(s.exit),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showLinkError(BuildContext context, ExitDialogStrings s) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(s.linkError)));
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.strings, required this.onRetry});

  final ExitDialogStrings strings;

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 34, color: scheme.outline),
            const SizedBox(height: 10),
            Text(
              strings.loadError,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({required this.app, required this.lang, required this.onTap});

  final String lang;

  final RecommendedApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.network(
                  app.iconUrl.toString(),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 52,
                    height: 52,
                    color: scheme.primaryContainer,
                    child: Icon(
                      Icons.videogame_asset_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      app.description(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.open_in_new_rounded, size: 19, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
