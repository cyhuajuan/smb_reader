import '../entities/server.dart';
import '../entities/book.dart';

/// 存储服务接口
abstract class StorageService {
  Future<List<Server>> loadServers();
  Future<void> saveServers(List<Server> servers);

  Future<List<Book>> loadBooks();
  Future<void> saveBooks(List<Book> books);
}
