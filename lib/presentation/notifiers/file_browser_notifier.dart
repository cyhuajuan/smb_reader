import 'package:flutter/foundation.dart';
import '../../domain/entities/server.dart';
import '../../domain/entities/smb_file.dart';
import '../../data/repositories/server_repository_impl.dart';

/// 文件浏览器状态管理
class FileBrowserNotifier extends ChangeNotifier {
  final ServerRepository _repository;

  Server? _currentServer;
  List<SmbFile> _files = [];
  List<String> _pathHistory = ['/'];
  bool _isLoading = false;
  String? _error;

  FileBrowserNotifier(this._repository);

  Server? get currentServer => _currentServer;
  List<SmbFile> get files => List.unmodifiable(_files);
  String get currentPath => _pathHistory.last;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get canGoBack => _pathHistory.length > 1;

  void setServer(Server server) {
    _currentServer = server;
    _pathHistory = ['/'];
    _files = [];
    notifyListeners();
  }

  Future<void> browse({String? serverId, Server? server}) async {
    if (server != null) {
      setServer(server);
    }

    if (_currentServer == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _files = await _repository.browseFiles(_currentServer!, currentPath);
    } catch (e) {
      _error = '加载文件列表失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> navigateToFolder(String folderName) async {
    _pathHistory.add('$currentPath/$folderName'.replaceAll('//', '/'));
    await browse();
  }

  Future<void> navigateBack() async {
    if (_pathHistory.length > 1) {
      _pathHistory.removeLast();
      await browse();
    }
  }

  void reset() {
    _currentServer = null;
    _files = [];
    _pathHistory = ['/'];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
