import 'package:flutter/material.dart';
import '../../../../domain/entities/server.dart';

/// 删除确认对话框
Future<bool?> showDeleteConfirmDialog(BuildContext context, Server server) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('删除服务器'),
      content: Text('确定要删除服务器 "${server.name}" 吗？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('删除'),
        ),
      ],
    ),
  );
}
