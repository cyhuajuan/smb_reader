import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/server.dart';
import '../../notifiers/file_browser_notifier.dart';
import '../../notifiers/bookshelf_notifier.dart';
import 'widgets/file_list_tile.dart';

/// 文件浏览器页面
class FileBrowserScreen extends StatefulWidget {
  final Server server;

  const FileBrowserScreen({super.key, required this.server});

  @override
  State<FileBrowserScreen> createState() => _FileBrowserScreenState();
}

class _FileBrowserScreenState extends State<FileBrowserScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FileBrowserNotifier>().browse(server: widget.server);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.server.name),
        centerTitle: true,
        actions: [
          Consumer<FileBrowserNotifier>(
            builder: (context, notifier, _) {
              if (notifier.canGoBack) {
                return IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: '返回上级目录',
                  onPressed: () => notifier.navigateBack(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<FileBrowserNotifier>(
        builder: (context, notifier, child) {
          if (notifier.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notifier.error != null) {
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
                    onPressed: () => notifier.browse(server: widget.server),
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          if (notifier.files.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_off_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '此目录为空',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // 路径导航
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.folder_open,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notifier.currentPath,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // 文件列表
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => notifier.browse(server: widget.server),
                  child: ListView.separated(
                    itemCount: notifier.files.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 72,
                    ),
                    itemBuilder: (context, index) {
                      final file = notifier.files[index];
                      return FileListTile(
                        file: file,
                        onTap: () {
                          if (file.isDirectory) {
                            notifier.navigateToFolder(file.name);
                          } else {
                            _showFileInfo(context, file);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showFileInfo(BuildContext context, file) {
    final isTxtFile = file.name.toLowerCase().endsWith('.txt');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('文件信息'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(label: '名称', value: file.name),
            _InfoRow(label: '路径', value: file.path),
            _InfoRow(label: '大小', value: file.sizeFormatted),
            if (file.modifiedTime != null)
              _InfoRow(
                label: '修改时间',
                value: file.modifiedTime.toString().substring(0, 16),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('关闭'),
          ),
          if (isTxtFile)
            FilledButton(
              onPressed: () => _addToBookshelf(dialogContext, file),
              child: const Text('添加到书架'),
            ),
        ],
      ),
    );
  }

  Future<void> _addToBookshelf(BuildContext dialogContext, file) async {
    Navigator.pop(dialogContext);

    final bookshelfNotifier = context.read<BookshelfNotifier>();
    final success = await bookshelfNotifier.addBook(
      file: file,
      server: widget.server,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已添加到书架')),
      );
    } else {
      final errorMessage = bookshelfNotifier.error ?? '添加失败';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
