import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lời mời đánh giá app đang chạy, bấm vào thì mở trang cửa hàng.
class RatingPrompt {
  const RatingPrompt({
    required this.storeUrl,
    this.title = 'Enjoying the app?',
    this.body = 'Rate us on the store, it really helps!',
    this.showFrom = 3,
  });

  final Uri storeUrl;
  final String title, body;

  /// Bắt đầu hiện từ lần mở hộp thoại thứ mấy, để không mời người mới dùng.
  final int showFrom;
}

const _countKey = 'binbird_exit_dialog.open_count';
const _openedKey = 'binbird_exit_dialog.rating_opened';

/// Đếm thêm một lần mở hộp thoại và cho biết có nên hiện thẻ không.
/// Không đọc được bộ nhớ thì thôi không mời, không được cản việc thoát app.
Future<bool> shouldShowRating(RatingPrompt prompt) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_openedKey) ?? false) return false;
    final count = (prefs.getInt(_countKey) ?? 0) + 1;
    await prefs.setInt(_countKey, count);
    return count >= prompt.showFrom;
  } catch (_) {
    return false;
  }
}

/// Người dùng đã mở trang đánh giá: từ nay không mời nữa.
Future<void> markRatingOpened() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_openedKey, true);
  } catch (_) {
    // Không lưu được thì lần sau mời lại, không sao.
  }
}

class RatingCard extends StatelessWidget {
  const RatingCard({
    super.key,
    required this.prompt,
    required this.compact,
    required this.onTap,
  });

  final RatingPrompt prompt;

  /// Màn hình thấp: chỉ còn một dòng, giữ [RatingPrompt.body] vì đó là lời mời.
  final bool compact;
  final VoidCallback onTap;

  static const _star = Color(0xFFF5A300);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final headline = Text(
      compact ? prompt.body : prompt.title,
      maxLines: compact ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: text.titleSmall?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
    );
    return Material(
      color: Color.alphaBlend(_star.withValues(alpha: 0.14), scheme.surface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: _star.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: compact ? 8 : 12,
          ),
          child: Row(
            children: [
              if (compact) ...[
                const Icon(Icons.star_rounded, size: 22, color: _star),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: compact
                    ? headline
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Chỉ để trang trí, cả thẻ là một nút.
                          Row(
                            children: [
                              for (var i = 0; i < 5; i++)
                                const Icon(
                                  Icons.star_rounded,
                                  size: 20,
                                  color: _star,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          headline,
                          const SizedBox(height: 2),
                          Text(
                            prompt.body,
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
