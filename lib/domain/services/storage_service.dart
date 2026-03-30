import '../entities/server.dart';

/// 存储服务接口
abstract class StorageService {
  Future<List<Server>> loadServers();
  Future<void> saveServers(List<Server> servers);
}
