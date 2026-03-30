import 'dart:typed_data';

import 'package:smb_connect/smb_connect.dart' as smb;

import '../../domain/entities/server.dart';
import '../../domain/entities/smb_file.dart';
import '../../domain/services/encoding_service.dart';
import '../../domain/services/storage_service.dart';

/// 服务器仓库接口
abstract class ServerRepository {
  Future<List<Server>> getServers();
  Future<void> addServer(Server server);
  Future<void> updateServer(Server server);
  Future<void> deleteServer(String id);
  Future<bool> testConnection(Server server);
  Future<List<SmbFile>> browseFiles(Server server, String path);
  Future<List<SmbFile>> listShares(Server server);
  Future<String> readFileContent(Server server, String path,
      {String? encoding});
  Future<(String, String)> readFileContentWithEncoding(
    Server server,
    String path, {
    String? preferredEncoding,
  });
}

/// SMB连接封装类
class SmbConnection {
  final String host;
  final String username;
  final String? password;
  final String? shareName;
  smb.SmbConnect? _connect;

  SmbConnection({
    required this.host,
    required this.username,
    this.password,
    this.shareName,
  });

  Future<smb.SmbConnect> get connection async {
    if (_connect != null) return _connect!;
    _connect = await smb.SmbConnect.connectAuth(
      host: host,
      domain: '',
      username: username,
      password: password ?? '',
    );
    return _connect!;
  }

  /// 确保连接已建立，如果连接失败会抛出异常
  Future<smb.SmbConnect> ensureConnected() async {
    return connection;
  }

  Future<void> close() async {
    await _connect?.close();
    _connect = null;
  }
}

/// 服务器仓库实现
class ServerRepositoryImpl implements ServerRepository {
  final StorageService _storageService;
  final Map<String, SmbConnection> _connectionCache = {};

  ServerRepositoryImpl(this._storageService);

  String _getCacheKey(Server server) => server.id;

  SmbConnection _getConnection(Server server) {
    return _connectionCache.putIfAbsent(
      _getCacheKey(server),
      () => SmbConnection(
        host: server.host,
        username: server.username,
        password: server.password,
        shareName: server.shareName.isEmpty ? null : server.shareName,
      ),
    );
  }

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
    await _connectionCache.remove(_getCacheKey(server))?.close();
  }

  @override
  Future<void> deleteServer(String id) async {
    final servers = await _storageService.loadServers();
    servers.removeWhere((s) => s.id == id);
    await _storageService.saveServers(servers);
    final connection = _connectionCache.remove(id);
    await connection?.close();
  }

  @override
  Future<bool> testConnection(Server server) async {
    SmbConnection? connection;
    try {
      connection = _getConnection(server);
      final connect = await connection.connection;
      await connect.listShares();
      return true;
    } catch (e) {
      return false;
    } finally {
      await connection?.close();
      _connectionCache.remove(_getCacheKey(server));
    }
  }

  @override
  Future<List<SmbFile>> listShares(Server server) async {
    final connection = _getConnection(server);
    try {
      final connect = await connection.connection;
      final shares = await connect.listShares();
      return shares
          .map((share) => SmbFile(
                name: share.name,
                path: share.path,
                type: SmbFileType.directory,
                modifiedTime: null,
              ))
          .toList();
    } finally {
      await connection.close();
      _connectionCache.remove(_getCacheKey(server));
    }
  }

  @override
  Future<List<SmbFile>> browseFiles(Server server, String path) async {
    final connection = _getConnection(server);

    // 如果没有共享名称，且路径是根目录，显示共享列表
    if (server.shareName.isEmpty && (path.isEmpty || path == '/')) {
      return listShares(server);
    }

    try {
      final connect = await connection.connection;

      // 构建SMB路径
      String smbPath;
      if (server.shareName.isEmpty) {
        smbPath = path;
      } else {
        if (path.startsWith('/')) {
          smbPath = path;
        } else {
          smbPath = '/${server.shareName}/$path'.replaceAll('//', '/');
        }
      }

      final folder = await connect.file(smbPath);
      final files = await connect.listFiles(folder);

      return files
          .map((file) => SmbFile(
                name: file.name,
                path: file.path,
                type: file.isDirectory()
                    ? SmbFileType.directory
                    : SmbFileType.file,
                size: file.size,
                modifiedTime: file.lastModified > 0
                    ? DateTime.fromMillisecondsSinceEpoch(file.lastModified)
                    : null,
              ))
          .toList();
    } finally {
      await connection.close();
      _connectionCache.remove(_getCacheKey(server));
    }
  }

  @override
  Future<String> readFileContent(Server server, String path,
      {String? encoding}) async {
    final connection = _getConnection(server);

    try {
      // 先确保连接已建立，如果连接失败会在这里抛出
      final connect = await connection.ensureConnected();

      String smbPath;
      if (server.shareName.isEmpty) {
        smbPath = path;
      } else {
        if (path.startsWith('/')) {
          smbPath = path;
        } else {
          smbPath = '/${server.shareName}/$path'.replaceAll('//', '/');
        }
      }

      final file = await connect.file(smbPath);

      // 文件大小限制为 10MB，防止内存溢出
      const maxFileSize = 10 * 1024 * 1024;
      if (file.size > maxFileSize) {
        throw Exception('文件过大，无法读取');
      }

      final stream = await connect.openRead(file);
      final chunks = <int>[];
      await for (final chunk in stream) {
        chunks.addAll(chunk);
      }
      return EncodingService.decode(
        Uint8List.fromList(chunks),
        preferredEncoding: encoding,
      );
    } finally {
      await connection.close();
      _connectionCache.remove(_getCacheKey(server));
    }
  }

  @override
  Future<(String, String)> readFileContentWithEncoding(
    Server server,
    String path, {
    String? preferredEncoding,
  }) async {
    final connection = _getConnection(server);

    try {
      final connect = await connection.connection;

      String smbPath;
      if (server.shareName.isEmpty) {
        smbPath = path;
      } else {
        if (path.startsWith('/')) {
          smbPath = path;
        } else {
          smbPath = '/${server.shareName}/$path'.replaceAll('//', '/');
        }
      }

      final file = await connect.file(smbPath);

      const maxFileSize = 10 * 1024 * 1024;
      if (file.size > maxFileSize) {
        throw Exception('文件过大，无法读取');
      }

      final stream = await connect.openRead(file);
      final chunks = <int>[];
      await for (final chunk in stream) {
        chunks.addAll(chunk);
      }

      final bytes = Uint8List.fromList(chunks);

      // 如果指定了编码偏好，先用该编码尝试
      if (preferredEncoding != null && preferredEncoding != 'utf-8') {
        final content = EncodingService.decode(bytes,
            preferredEncoding: preferredEncoding);
        return (content, preferredEncoding);
      }

      // 自动检测编码
      final (content, detectedEncoding) =
          EncodingService.decodeWithAutoDetect(bytes);
      return (content, detectedEncoding);
    } finally {
      await connection.close();
      _connectionCache.remove(_getCacheKey(server));
    }
  }
}
