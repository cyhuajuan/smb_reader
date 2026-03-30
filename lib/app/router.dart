import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../domain/entities/server.dart';
import '../presentation/screens/server_list/server_list_screen.dart';
import '../presentation/screens/add_edit_server/add_edit_server_screen.dart';
import '../presentation/screens/file_browser/file_browser_screen.dart';
import '../presentation/screens/bookshelf/bookshelf_screen.dart';
import '../presentation/screens/reader/reader_screen.dart';
import '../presentation/screens/main_shell/main_shell_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/bookshelf',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShellScreen(child: child),
      routes: [
        GoRoute(
          path: '/bookshelf',
          name: 'bookshelf',
          builder: (context, state) => const BookshelfScreen(),
        ),
        GoRoute(
          path: '/servers',
          name: 'server-list',
          builder: (context, state) => const ServerListScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/servers/add',
      name: 'add-server',
      builder: (context, state) => const AddEditServerScreen(),
    ),
    GoRoute(
      path: '/servers/:id/edit',
      name: 'edit-server',
      builder: (context, state) {
        final server = state.extra as Server;
        return AddEditServerScreen(server: server);
      },
    ),
    GoRoute(
      path: '/servers/:id/browser',
      name: 'file-browser',
      builder: (context, state) {
        final server = state.extra as Server;
        return FileBrowserScreen(server: server);
      },
    ),
    GoRoute(
      path: '/reader/:bookId',
      name: 'reader',
      builder: (context, state) {
        final bookId = state.pathParameters['bookId']!;
        return ReaderScreen(bookId: bookId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('错误')),
    body: Center(
      child: Text('页面未找到: ${state.uri}'),
    ),
  ),
);
