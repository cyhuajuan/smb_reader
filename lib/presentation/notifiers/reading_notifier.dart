import 'package:flutter/foundation.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/server.dart';
import '../../data/repositories/server_repository_impl.dart';

/// 阅读状态管理
class ReadingNotifier extends ChangeNotifier {
  final ServerRepository _serverRepository;

  Book? _book;
  String _content = '';
  bool _isLoading = false;
  String? _error;

  ReadingNotifier(this._serverRepository);

  Book? get book => _book;
  String get content => _content;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// 加载小说内容
  Future<void> loadBook(Book book, List<Server> servers) async {
    _book = book;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final server = servers.firstWhere(
        (s) => s.id == book.serverId,
        orElse: () => throw Exception('服务器不存在'),
      );
      _content = await _serverRepository.readFileContent(server, book.filePath);
    } catch (e) {
      _error = '加载小说内容失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 清除状态
  void clear() {
    _book = null;
    _content = '';
    _error = null;
    notifyListeners();
  }
}
