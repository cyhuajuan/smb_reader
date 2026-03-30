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
  static const List<String> supportedBackgroundColors = ['white', 'parchment', 'dark'];

  /// 背景色对应的颜色值
  static const Map<String, int> backgroundColorValues = {
    'white': 0xFFFFFFFF,
    'parchment': 0xFFF5E6C8,
    'dark': 0xFF2D2D2D,
  };

  /// 背景色对应的文字颜色
  static const Map<String, int> backgroundTextColorValues = {
    'white': 0xFF121212, // black87
    'parchment': 0xFF3E2723,
    'dark': 0xFFE0E0E0,
  };

  /// 背景色对应的图标颜色（比文字颜色稍暗）
  static const Map<String, int> backgroundIconColorValues = {
    'white': 0xFF757575, // grey[600]
    'parchment': 0xFF5D4037, // brown[600]
    'dark': 0xFF9E9E9E, // grey[400]
  };

  /// 背景色对应的显示标签
  static const Map<String, String> backgroundColorLabels = {
    'white': '经典白色',
    'parchment': '羊皮纸',
    'dark': '夜间模式',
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
