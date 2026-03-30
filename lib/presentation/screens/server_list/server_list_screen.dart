import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/server.dart';
import '../../notifiers/server_notifier.dart';
import 'widgets/server_card.dart';
import 'widgets/delete_confirm_dialog.dart';

/// 服务器列表页面
class ServerListScreen extends StatefulWidget {
  const ServerListScreen({super.key});

  @override
  State<ServerListScreen> createState() => _ServerListScreenState();
}

class _ServerListScreenState extends State<ServerListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ServerNotifier>().loadServers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('服务器管理'),
        centerTitle: true,
      ),
      body: Consumer<ServerNotifier>(
        builder: (context, notifier, child) {
          if (notifier.isLoading && notifier.servers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notifier.error != null && notifier.servers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(notifier.error!),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => notifier.loadServers(),
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          if (notifier.servers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.dns_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '暂无服务器',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击右下角按钮添加服务器',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => notifier.loadServers(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: notifier.servers.length,
              itemBuilder: (context, index) {
                final server = notifier.servers[index];
                return ServerCard(
                  server: server,
                  onTap: () => _onBrowse(server),
                  onEdit: () => _onEdit(server),
                  onDelete: () => _onDelete(server),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/servers/add'),
        icon: const Icon(Icons.add),
        label: const Text('添加服务器'),
      ),
    );
  }

  void _onBrowse(Server server) {
    context.push('/servers/${server.id}/browser', extra: server);
  }

  void _onEdit(Server server) {
    context.push('/servers/${server.id}/edit', extra: server);
  }

  Future<void> _onDelete(Server server) async {
    final confirmed = await showDeleteConfirmDialog(context, server);
    if (confirmed == true && mounted) {
      await context.read<ServerNotifier>().deleteServer(server.id);
    }
  }
}
