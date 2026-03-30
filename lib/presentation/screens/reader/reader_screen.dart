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

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _hasRestoredPosition = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBook();
    });
  }

  Future<void> _loadBook() async {
    final bookshelfNotifier = context.read<BookshelfNotifier>();
    final serverNotifier = context.read<ServerNotifier>();
    final readingNotifier = context.read<ReadingNotifier>();

    final book = bookshelfNotifier.getBookById(widget.bookId);
    if (book != null) {
      await readingNotifier.loadBook(book, serverNotifier.servers);

      // 恢复滚动位置
      if (!_hasRestoredPosition && book.readingProgress > 0) {
        _hasRestoredPosition = true;
        _restoreScrollPosition(book.readingProgress);
      }
    }
  }

  void _restoreScrollPosition(double progress) {
    if (!_scrollController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        _scrollController.jumpTo(maxScroll * progress);
      }
    });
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

  void _saveProgress() {
    final progress = _calculateScrollProgress();
    context.read<BookshelfNotifier>().updateReadingProgress(
          widget.bookId,
          progress,
        );
  }

  @override
  void dispose() {
    _saveProgress();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ReadingNotifier>(
          builder: (context, notifier, _) {
            return Text(notifier.book?.name ?? '阅读');
          },
        ),
        centerTitle: true,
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
    );
  }
}
