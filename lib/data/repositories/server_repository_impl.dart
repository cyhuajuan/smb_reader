import 'dart:math';
import '../../domain/entities/server.dart';
import '../../domain/entities/smb_file.dart';
import '../../domain/services/storage_service.dart';

/// 服务器仓库接口
abstract class ServerRepository {
  Future<List<Server>> getServers();
  Future<void> addServer(Server server);
  Future<void> updateServer(Server server);
  Future<void> deleteServer(String id);
  Future<bool> testConnection(Server server);
  Future<List<SmbFile>> browseFiles(Server server, String path);
}

/// 服务器仓库实现
class ServerRepositoryImpl implements ServerRepository {
  final StorageService _storageService;
  final Random _random = Random();

  ServerRepositoryImpl(this._storageService);

  @override
  Future<List<Server>> getServers() async {
    return _storageService.loadServers();
  }

  @override
  Future<void> addServer(Server server) async {
    final servers = await _storageService.loadServers();
    servers.add(server);
    await _storageService.saveServers(servers);
  }

  @override
  Future<void> updateServer(Server server) async {
    final servers = await _storageService.loadServers();
    final index = servers.indexWhere((s) => s.id == server.id);
    if (index != -1) {
      servers[index] = server;
      await _storageService.saveServers(servers);
    }
  }

  @override
  Future<void> deleteServer(String id) async {
    final servers = await _storageService.loadServers();
    servers.removeWhere((s) => s.id == id);
    await _storageService.saveServers(servers);
  }

  @override
  Future<bool> testConnection(Server server) async {
    // 模拟2-3秒的连接测试
    await Future.delayed(Duration(seconds: 2 + _random.nextInt(2)));
    // 模拟90%成功率
    return _random.nextDouble() < 0.9;
  }

  @override
  Future<List<SmbFile>> browseFiles(Server server, String path) async {
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 500));

    // 返回模拟文件数据
    return _generateMockFiles(server, path);
  }

  List<SmbFile> _generateMockFiles(Server server, String path) {
    final currentPath = path.isEmpty ? '/' : path;

    return [
      SmbFile(
        name: 'Documents',
        path: '$currentPath/Documents',
        type: SmbFileType.directory,
        modifiedTime: DateTime.now().subtract(const Duration(days: 1)),
      ),
      SmbFile(
        name: 'Pictures',
        path: '$currentPath/Pictures',
        type: SmbFileType.directory,
        modifiedTime: DateTime.now().subtract(const Duration(days: 2)),
      ),
      SmbFile(
        name: 'Videos',
        path: '$currentPath/Videos',
        type: SmbFileType.directory,
        modifiedTime: DateTime.now().subtract(const Duration(days: 3)),
      ),
      SmbFile(
        name: 'readme.txt',
        path: '$currentPath/readme.txt',
        type: SmbFileType.file,
        size: 1024,
        modifiedTime: DateTime.now().subtract(const Duration(days: 5)),
      ),
      SmbFile(
        name: 'report.pdf',
        path: '$currentPath/report.pdf',
        type: SmbFileType.file,
        size: 1024 * 512,
        modifiedTime: DateTime.now().subtract(const Duration(days: 10)),
      ),
      SmbFile(
        name: 'photo.jpg',
        path: '$currentPath/photo.jpg',
        type: SmbFileType.file,
        size: 1024 * 1024 * 2,
        modifiedTime: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ];
  }
}
