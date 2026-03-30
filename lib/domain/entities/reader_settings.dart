import 'dart:convert';

/// 阅读设置实体
class ReaderSettings {
  final double fontSize;
  final String backgroundColor;

  const ReaderSettings({
    this.fontSize = 18.0,
    this.backgroundColor = 'white',
  });

  /// 最小字体大小
  static const double minFontSize = 12.0;

  /// 最大字体大小
  static const double maxFontSize = 28.0;

  /// 字体大小步进值
  static const double fontSizeStep = 1.0;

  /// 支持的背景色
  static const List<String> supportedBackgroundColors = ['white', 'parchment'];

  /// 背景色对应的颜色值
  static const Map<String, int> backgroundColorValues = {
    'white': 0xFFFFFFFF,
    'parchment': 0xFFF5E6C8,
  };

  ReaderSettings copyWith({
    double? fontSize,
    String? backgroundColor,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'backgroundColor': backgroundColor,
    };
  }

  factory ReaderSettings.fromJson(Map<String, dynamic> json) {
    return ReaderSettings(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18.0,
      backgroundColor: json['backgroundColor'] as String? ?? 'white',
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory ReaderSettings.fromJsonString(String jsonString) {
    return ReaderSettings.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }
}
