import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/server.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/reader_settings.dart';
import '../../domain/services/storage_service.dart';

/// 本地存储数据源，实现 StorageService 接口
class LocalStorageDataSource implements StorageService {
  static const String _serversKey = 'smb_servers';
  static const String _booksKey = 'novels';
  static const String _readerSettingsKey = 'reader_settings';
  final SharedPreferences _prefs;

  LocalStorageDataSource(this._prefs);

  @override
  Future<List<Server>> loadServers() async {
    final jsonString = _prefs.getString(_serversKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList
        .map((json) => Server.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveServers(List<Server> servers) async {
    final jsonList = servers.map((s) => s.toJson()).toList();
    await _prefs.setString(_serversKey, jsonEncode(jsonList));
  }

  @override
  Future<List<Book>> loadBooks() async {
    final jsonString = _prefs.getString(_booksKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList
        .map((json) => Book.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveBooks(List<Book> books) async {
    final jsonList = books.map((b) => b.toJson()).toList();
    await _prefs.setString(_booksKey, jsonEncode(jsonList));
  }

  @override
  Future<ReaderSettings> loadReaderSettings() async {
    final jsonString = _prefs.getString(_readerSettingsKey);
    if (jsonString == null || jsonString.isEmpty) {
      return const ReaderSettings();
    }
    return ReaderSettings.fromJsonString(jsonString);
  }

  @override
  Future<void> saveReaderSettings(ReaderSettings settings) async {
    await _prefs.setString(_readerSettingsKey, settings.toJsonString());
  }
}
