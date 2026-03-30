import 'package:flutter/foundation.dart';
import '../../domain/entities/server.dart';
import '../../data/repositories/server_repository_impl.dart';

/// 服务器列表状态管理
class ServerNotifier extends ChangeNotifier {
  final ServerRepository _repository;

  List<Server> _servers = [];
  bool _isLoading = false;
  String? _error;

  ServerNotifier(this._repository);

  List<Server> get servers => List.unmodifiable(_servers);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Server? getServerById(String id) {
    try {
      return _servers.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadServers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _servers = await _repository.getServers();
    } catch (e) {
      _error = '加载服务器列表失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addServer(Server server) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.addServer(server);
      _servers = await _repository.getServers();
      return true;
    } catch (e) {
      _error = '添加服务器失败: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateServer(Server server) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.updateServer(server);
      _servers = await _repository.getServers();
      return true;
    } catch (e) {
      _error = '更新服务器失败: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteServer(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteServer(id);
      _servers = await _repository.getServers();
      return true;
    } catch (e) {
      _error = '删除服务器失败: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> testConnection(Server server) async {
    try {
      return await _repository.testConnection(server);
    } catch (e) {
      _error = '测试连接失败: $e';
      notifyListeners();
      return false;
    }
  }
}
