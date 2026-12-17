class RecommendedApp {
  const RecommendedApp({
    required this.name,
    required this.descriptions,
    required this.iconUrl,
    required this.storeUrl,
  });

  final String name;

  /// Mô tả theo mã ngôn ngữ (`vi`, `en`, ...).
  final Map<String, String> descriptions;
  final Uri iconUrl;
  final Uri storeUrl;

  /// Mô tả đúng ngôn ngữ [lang]; thiếu thì dùng tiếng Anh, rồi bản bất kỳ.
  String description(String lang) =>
      descriptions[lang] ??
      descriptions['en'] ??
      (descriptions.values.isEmpty ? '' : descriptions.values.first);

  /// Bỏ các app có link store chứa [exclude] (thường là chính app đang chạy,
  /// ví dụ package name hoặc id App Store).
  static List<RecommendedApp> parse(Object? json, {String? exclude}) {
    if (json is! Map<String, dynamic> || json['apps'] is! List) {
      throw const FormatException('Invalid app catalog');
    }

    final apps = (json['apps'] as List)
        .whereType<Map<String, dynamic>>()
        .map(_fromJson)
        .whereType<RecommendedApp>()
        .where(
          (a) => exclude == null || !a.storeUrl.toString().contains(exclude),
        )
        .toList();
    if (apps.isEmpty) throw const FormatException('Empty app catalog');
    return apps;
  }

  static RecommendedApp? _fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final description = _descriptions(json['desc']);
    final icon = _httpsUri(json['icon']);
    final store = _httpsUri(json['url']);
    if (name is! String ||
        name.trim().isEmpty ||
        description.isEmpty ||
        icon == null ||
        store == null) {
      return null;
    }
    return RecommendedApp(
      name: name,
      descriptions: description,
      iconUrl: icon,
      storeUrl: store,
    );
  }

  /// `desc` có thể là chuỗi đơn (catalog cũ) hoặc map ngôn ngữ → mô tả.
  static Map<String, String> _descriptions(Object? value) {
    if (value is String) return value.isEmpty ? const {} : {'en': value};
    if (value is! Map) return const {};
    return {
      for (final e in value.entries)
        if (e.key is String &&
            e.value is String &&
            (e.value as String).isNotEmpty)
          e.key as String: e.value as String,
    };
  }

  static Uri? _httpsUri(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    return uri?.scheme == 'https' && uri!.host.isNotEmpty ? uri : null;
  }
}
