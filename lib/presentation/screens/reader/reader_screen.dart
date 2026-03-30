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
    final chunkIndex = _estimateChunkIndex(visibleTop);
    notifier.updateCurrentChunk(chunkIndex);
  }

  int _estimateChunkIndex(double scrollOffset) {
    final notifier = context.read<ReadingNotifier>();
    if (notifier.chunks.isEmpty) return 0;

    // 估算每个 chunk 的平均高度
    // 假设每个字符约 14 像素高（bodyLarge + 1.8 line height）
    const avgCharHeight = 25.0;
    final charsPerChunk = ReadingNotifier.chunkSize;
    final avgChunkHeight = charsPerChunk * avgCharHeight;

    final estimatedIndex = (scrollOffset / avgChunkHeight).round();
    return estimatedIndex.clamp(0, notifier.chunks.length - 1);
  }

  void _saveProgress() {
    if (!_scrollController.hasClients) return;

    final notifier = context.read<ReadingNotifier>();
    context.read<BookshelfNotifier>().updateReadingProgress(
          widget.bookId,
          notifier.readingProgress,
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
                value: notifier.readingProgress,
                minHeight: 2,
              ),
              // 内容列表 - 虚拟化渲染
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: notifier.chunks.length,
                  cacheExtent: 2, // 缓存前后各2个item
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
