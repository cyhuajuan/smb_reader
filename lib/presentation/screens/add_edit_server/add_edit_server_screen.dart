import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/server.dart';
import '../../notifiers/server_notifier.dart';
import 'widgets/server_form.dart';

/// 添加/编辑服务器页面
class AddEditServerScreen extends StatefulWidget {
  final Server? server;

  const AddEditServerScreen({super.key, this.server});

  bool get isEditing => server != null;

  @override
  State<AddEditServerScreen> createState() => _AddEditServerScreenState();
}

class _AddEditServerScreenState extends State<AddEditServerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? '编辑服务器' : '添加服务器'),
        centerTitle: true,
      ),
      body: ServerForm(
        initialName: widget.server?.name,
        initialHost: widget.server?.host,
        initialPort: widget.server?.port,
        initialUsername: widget.server?.username,
        initialPassword: widget.server?.password,
        initialShareName: widget.server?.shareName,
        onSubmit: _onSubmit,
        onTestConnection: _onTestConnection,
      ),
    );
  }

  Future<void> _onTestConnection(
    String name,
    String host,
    int port,
    String username,
    String? password,
    String shareName,
  ) async {
    // 显示loading对话框
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('正在测试连接...'),
          ],
        ),
      ),
    );

    final testServer = Server(
      id: widget.server?.id ?? const Uuid().v4(),
      name: name,
      host: host,
      port: port,
      username: username,
      password: password,
      shareName: shareName,
    );

    final success =
        await context.read<ServerNotifier>().testConnection(testServer);

    if (mounted) {
      // 关闭loading对话框
      Navigator.pop(context);

      // 显示结果
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '连接成功！' : '连接失败，请检查配置'),
          backgroundColor: success
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _onSubmit(
    String name,
    String host,
    int port,
    String username,
    String? password,
    String shareName,
  ) async {
    final notifier = context.read<ServerNotifier>();

    final server = Server(
      id: widget.server?.id ?? const Uuid().v4(),
      name: name,
      host: host,
      port: port,
      username: username,
      password: password,
      shareName: shareName,
    );

    bool success;
    if (widget.isEditing) {
      success = await notifier.updateServer(server);
    } else {
      success = await notifier.addServer(server);
    }

    if (mounted) {
      if (success) {
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(notifier.error ?? '保存失败'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
