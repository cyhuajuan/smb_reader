import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../notifiers/bookshelf_notifier.dart';
import '../../notifiers/reading_notifier.dart';
import '../../notifiers/server_notifier.dart';

/// 阅读页面
class ReaderScreen extends StatefulWidget {
  final String bookId;

  const ReaderScreen({super.key, required this.bookId});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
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
      _restoreScrollPosition(book.readingProgress);
    }
  }

  void _restoreScrollPosition(double progress) {
    if (_scrollController.hasClients && progress > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        _scrollController.jumpTo(maxScroll * progress);
      });
    }
  }

  void _saveProgress() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final progress = maxScroll > 0 ? currentScroll / maxScroll : 0.0;

    context.read<BookshelfNotifier>().updateReadingProgress(
          widget.bookId,
          progress.clamp(0.0, 1.0),
        );
  }

  @override
  void dispose() {
    _saveProgress();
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

          if (notifier.content.isEmpty) {
            return const Center(
              child: Text('小说内容为空'),
            );
          }

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Text(
              notifier.content,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.8,
                  ),
            ),
          );
        },
      ),
    );
  }
}
