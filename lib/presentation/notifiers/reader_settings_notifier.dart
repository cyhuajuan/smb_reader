import 'package:flutter/material.dart';
import '../../domain/entities/reader_settings.dart';
import '../../domain/services/storage_service.dart';

/// 阅读设置状态管理
class ReaderSettingsNotifier extends ChangeNotifier {
  final StorageService _storageService;
  ReaderSettings _settings = const ReaderSettings();

  ReaderSettingsNotifier(this._storageService);

  ReaderSettings get settings => _settings;
  double get fontSize => _settings.fontSize;
  String get backgroundColor => _settings.backgroundColor;

  /// 背景色对应的 Color 值
  Color get backgroundColorValue {
    final colorInt = ReaderSettings.backgroundColorValues[_settings.backgroundColor];
    return colorInt != null ? Color(colorInt) : Colors.white;
  }

  /// 加载设置
  Future<void> loadSettings() async {
    try {
      _settings = await _storageService.loadReaderSettings();
    } catch (e) {
      _settings = const ReaderSettings();
    }
    notifyListeners();
  }

  /// 更新字体大小
  Future<void> setFontSize(double size) async {
    final clampedSize = size.clamp(
      ReaderSettings.minFontSize,
      ReaderSettings.maxFontSize,
    );
    if (clampedSize == _settings.fontSize) return;

    _settings = _settings.copyWith(fontSize: clampedSize);
    notifyListeners();
    await _storageService.saveReaderSettings(_settings);
  }

  /// 增加字体大小
  Future<void> increaseFontSize() async {
    await setFontSize(_settings.fontSize + ReaderSettings.fontSizeStep);
  }

  /// 减少字体大小
  Future<void> decreaseFontSize() async {
    await setFontSize(_settings.fontSize - ReaderSettings.fontSizeStep);
  }

  /// 更新背景色
  Future<void> setBackgroundColor(String color) async {
    if (!ReaderSettings.supportedBackgroundColors.contains(color)) return;
    if (color == _settings.backgroundColor) return;

    _settings = _settings.copyWith(backgroundColor: color);
    notifyListeners();
    await _storageService.saveReaderSettings(_settings);
  }
}
