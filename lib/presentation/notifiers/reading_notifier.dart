import 'package:flutter/foundation.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/server.dart';
import '../../data/repositories/server_repository_impl.dart';

/// 阅读状态管理
class ReadingNotifier extends ChangeNotifier {
  final ServerRepository _serverRepository;

  Book? _book;
  String _content = '';
  List<String> _chunks = [];
  int _currentChunkIndex = 0;
  bool _isLoading = false;
  String? _error;

  /// 每个 chunk 的字符数（用于虚拟化）
  static const int chunkSize = 8000;

  ReadingNotifier(this._serverRepository);

  Book? get book => _book;
  String get content => _content;
  List<String> get chunks => _chunks;
  int get currentChunkIndex => _currentChunkIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// 总字符数
  int get totalCharacters => _content.length;

  /// 阅读进度（0.0 - 1.0）
  double get readingProgress {
    if (_chunks.isEmpty || _currentChunkIndex >= _chunks.length) {
      return 0.0;
    }
    // 基于当前 chunk 位置计算进度
    return (_currentChunkIndex + 1) / _chunks.length;
  }

  /// 加载小说内容
  Future<void> loadBook(Book book, List<Server> servers) async {
    _book = book;
    _isLoading = true;
    _error = null;
    _chunks = [];
    _currentChunkIndex = 0;
    notifyListeners();

    try {
      final server = servers.firstWhere(
        (s) => s.id == book.serverId,
        orElse: () => throw Exception('服务器不存在'),
      );
      _content = await _serverRepository.readFileContent(
        server,
        book.filePath,
        encoding: book.encoding,
      );
      _splitIntoChunks();

      // 恢复阅读进度
      if (_book != null && _book!.readingProgress > 0) {
        _currentChunkIndex =
            ((_chunks.length - 1) * _book!.readingProgress).round();
        _currentChunkIndex = _currentChunkIndex.clamp(0, _chunks.length - 1);
      }
    } catch (e) {
      _error = '加载小说内容失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 将内容分割成多个 chunk，用于虚拟化渲染
  void _splitIntoChunks() {
    if (_content.isEmpty) {
      return;
    }

    _chunks = [];
    int start = 0;

    while (start < _content.length) {
      int end = start + chunkSize;

      // 尽量在段落边界处分隔，减少阅读中断
      if (end < _content.length) {
        // 查找最后一个换行符
        int lastNewline = _content.lastIndexOf('\n', end);
        if (lastNewline > start + chunkSize ~/ 2) {
          end = lastNewline + 1;
        }
      }

      _chunks.add(_content.substring(start, end.clamp(0, _content.length)));
      start = end;
    }
  }

  /// 更新当前 chunk 索引（由 ListView 滚动时调用）
  void updateCurrentChunk(int index) {
    if (index >= 0 && index < _chunks.length && index != _currentChunkIndex) {
      _currentChunkIndex = index;
      notifyListeners();
    }
  }

  /// 清除状态
  void clear() {
    _book = null;
    _content = '';
    _chunks = [];
    _currentChunkIndex = 0;
    _error = null;
    notifyListeners();
  }
}
