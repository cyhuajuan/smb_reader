import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../notifiers/bookshelf_notifier.dart';
import '../../notifiers/reading_notifier.dart';
import '../../notifiers/server_notifier.dart';

/// 阅读页面 - 虚拟化长列表实现
class ReaderScreen extends StatefulWidget {
  final String bookId;

  const ReaderScreen({super.key, required this.bookId});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  bool _hasRestoredPosition = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBook();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _saveProgress();
    }
  }

  Future<void> _loadBook() async {
    final bookshelfNotifier = context.read<BookshelfNotifier>();
    final serverNotifier = context.read<ServerNotifier>();
    final readingNotifier = context.read<ReadingNotifier>();

    // 如果服务器列表为空（还在加载中），先等待加载完成
    if (serverNotifier.servers.isEmpty) {
      await serverNotifier.loadServers();
    }

    final book = bookshelfNotifier.getBookById(widget.bookId);
    if (book != null) {
      await readingNotifier.loadBook(book, serverNotifier.servers);

      // 恢复滚动位置 - 需要等待 rebuild 完成，ListView 构建完成后才能恢复
      if (!_hasRestoredPosition && book.readingProgress > 0) {
        _hasRestoredPosition = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _restoreScrollPosition(book.readingProgress);
        });
      }
    }
  }

  Future<void> _reloadBook() async {
    _hasRestoredPosition = true;
    _scrollController.jumpTo(0);
    await _loadBook();
  }

  void _restoreScrollPosition(double progress) {
    if (!_scrollController.hasClients) return;

    // 使用 Timer 轮询重试，带有最大重试次数
    int attempts = 0;
    const maxAttempts = 10;

    void tryRestore() {
      if (!mounted || !_scrollController.hasClients) return;
      if (attempts >= maxAttempts) return;

      attempts++;
      final maxScroll = _scrollController.position.maxScrollExtent;

      if (maxScroll > 0) {
        _scrollController.jumpTo(maxScroll * progress);
      } else {
        Future.delayed(const Duration(milliseconds: 50), tryRestore);
      }
    }

    tryRestore();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    // 更新当前 chunk 索引
    final notifier = context.read<ReadingNotifier>();
    final visibleTop = _scrollController.offset;
    final estimatedIndex = _estimateChunkIndex(visibleTop, notifier.chunks.length);
    notifier.updateCurrentChunk(estimatedIndex);
  }

  int _estimateChunkIndex(double scrollOffset, int totalChunks) {
    if (totalChunks == 0) return 0;

    // 使用滚动百分比来估算当前 chunk
    if (!_scrollController.hasClients) return 0;

    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return 0;

    final progress = (scrollOffset / maxScroll).clamp(0.0, 1.0);
    return ((totalChunks - 1) * progress).round().clamp(0, totalChunks - 1);
  }

  double _calculateScrollProgress() {
    if (!_scrollController.hasClients) return 0.0;

    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return 0.0;

    final currentScroll = _scrollController.offset;
    return (currentScroll / maxScroll).clamp(0.0, 1.0);
  }

  Future<void> _saveProgress() async {
    if (_isSaving) return;
    _isSaving = true;

    try {
      final progress = _calculateScrollProgress();
      await context.read<BookshelfNotifier>().updateReadingProgress(
            widget.bookId,
            progress,
          );
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveProgress();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _saveProgress();
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: Consumer<ReadingNotifier>(
          builder: (context, notifier, _) {
            return Text(notifier.book?.name ?? '阅读');
          },
        ),
        centerTitle: true,
        actions: [
          Consumer<ReadingNotifier>(
            builder: (context, notifier, _) {
              final currentEncoding = notifier.book?.encoding ?? 'utf-8';
              return PopupMenuButton<String>(
                icon: const Icon(Icons.text_format),
                tooltip: '选择编码',
                onSelected: (encoding) async {
                  if (notifier.book != null) {
                    await context
                        .read<BookshelfNotifier>()
                        .updateBookEncoding(notifier.book!.id, encoding);
                    if (context.mounted) {
                      await _reloadBook();
                    }
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'utf-8',
                    child: Row(
                      children: [
                        if (currentEncoding == 'utf-8')
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 8),
                        const Text('UTF-8'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'gbk',
                    child: Row(
                      children: [
                        if (currentEncoding == 'gbk')
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 8),
                        const Text('GBK'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<ReadingNotifier>(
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
                    onPressed: _loadBook,
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          if (notifier.chunks.isEmpty) {
            return const Center(
              child: Text('小说内容为空'),
            );
          }

          return Column(
            children: [
              // 阅读进度条
              LinearProgressIndicator(
                value: _calculateScrollProgress(),
                minHeight: 2,
              ),
              // 内容列表 - 虚拟化渲染
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: notifier.chunks.length,
                  cacheExtent: 2,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        notifier.chunks[index],
                        style:
                            Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.8,
                                ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}
