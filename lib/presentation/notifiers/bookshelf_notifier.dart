import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/server.dart';
import '../../domain/entities/smb_file.dart';
import '../../domain/services/storage_service.dart';

/// 书架状态管理
class BookshelfNotifier extends ChangeNotifier {
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  List<Book> _books = [];
  bool _isLoading = false;
  String? _error;

  BookshelfNotifier(this._storageService);

  List<Book> get books => List.unmodifiable(_books);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _books.isEmpty;

  /// 加载书架数据
  Future<void> loadBooks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _books = await _storageService.loadBooks();
      _sortBooks();
    } catch (e) {
      _error = '加载书架失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 按最后阅读时间排序（最近阅读在前）
  void _sortBooks() {
    _books.sort((a, b) {
      final aTime = a.lastReadAt ?? a.createdAt;
      final bTime = b.lastReadAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });
  }

  /// 添加小说到书架
  Future<bool> addBook({
    required SmbFile file,
    required Server server,
  }) async {
    _error = null;

    // 检查是否已存在
    final exists = _books.any(
      (b) => b.serverId == server.id && b.filePath == file.path,
    );
    if (exists) {
      _error = '该小说已在书架中';
      notifyListeners();
      return false;
    }

    try {
      final book = Book(
        id: _uuid.v4(),
        name: file.name.replaceAll(RegExp(r'\.txt$', caseSensitive: false), ''),
        serverId: server.id,
        serverName: server.name,
        serverHost: server.host,
        shareName: server.shareName,
        filePath: file.path,
        fileSize: file.size,
        createdAt: DateTime.now(),
      );
      _books.add(book);
      _sortBooks();
      await _storageService.saveBooks(_books);
      notifyListeners();
      return true;
    } catch (e) {
      _error = '添加小说失败: $e';
      notifyListeners();
      return false;
    }
  }

  /// 从书架移除小说
  Future<void> removeBook(String id) async {
    try {
      _books.removeWhere((b) => b.id == id);
      await _storageService.saveBooks(_books);
      notifyListeners();
    } catch (e) {
      _error = '移除小说失败: $e';
      notifyListeners();
    }
  }

  /// 更新阅读进度
  Future<void> updateReadingProgress(String id, double progress) async {
    try {
      final index = _books.indexWhere((b) => b.id == id);
      if (index != -1) {
        _books[index] = _books[index].copyWith(
          readingProgress: progress,
          lastReadAt: DateTime.now(),
        );
        _sortBooks();
        await _storageService.saveBooks(_books);
        notifyListeners();
      }
    } catch (e) {
      _error = '更新阅读进度失败: $e';
      notifyListeners();
    }
  }

  /// 更新小说编码
  Future<void> updateBookEncoding(String id, String encoding) async {
    try {
      final index = _books.indexWhere((b) => b.id == id);
      if (index != -1) {
        _books[index] = _books[index].copyWith(encoding: encoding);
        await _storageService.saveBooks(_books);
        notifyListeners();
      }
    } catch (e) {
      _error = '更新编码失败: $e';
      notifyListeners();
    }
  }

  /// 获取指定小说
  Book? getBookById(String id) {
    return _books.cast<Book?>().firstWhere(
          (b) => b?.id == id,
          orElse: () => null,
        );
  }
}
