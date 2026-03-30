import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../domain/entities/server.dart';
import '../presentation/screens/server_list/server_list_screen.dart';
import '../presentation/screens/add_edit_server/add_edit_server_screen.dart';
import '../presentation/screens/file_browser/file_browser_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/servers',
  routes: [
    GoRoute(
      path: '/servers',
      name: 'server-list',
      builder: (context, state) => const ServerListScreen(),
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
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('错误')),
    body: Center(
      child: Text('页面未找到: ${state.uri}'),
    ),
  ),
);
