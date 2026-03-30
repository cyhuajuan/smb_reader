import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/datasources/local_storage_datasource.dart';
import '../data/repositories/server_repository_impl.dart';
import '../presentation/notifiers/file_browser_notifier.dart';
import '../presentation/notifiers/server_notifier.dart';
import '../presentation/notifiers/bookshelf_notifier.dart';
import '../presentation/notifiers/reading_notifier.dart';
import '../presentation/notifiers/reader_settings_notifier.dart';
import 'router.dart';

/// 主应用入口
class App extends StatelessWidget {
  final SharedPreferences sharedPreferences;

  const App({super.key, required this.sharedPreferences});

  @override
  Widget build(BuildContext context) {
    // 创建数据源和仓库
    final localStorageDataSource = LocalStorageDataSource(sharedPreferences);
    final ServerRepository serverRepository =
        ServerRepositoryImpl(localStorageDataSource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ServerNotifier(serverRepository)..loadServers(),
        ),
        ChangeNotifierProvider(
          create: (_) => FileBrowserNotifier(serverRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => BookshelfNotifier(localStorageDataSource)..loadBooks(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReadingNotifier(serverRepository),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ReaderSettingsNotifier(localStorageDataSource)..loadSettings(),
        ),
      ],
      child: MaterialApp.router(
        title: 'SMB Reader',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
