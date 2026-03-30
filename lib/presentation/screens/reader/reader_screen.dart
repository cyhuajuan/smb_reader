import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/reader_settings.dart';
import '../../notifiers/bookshelf_notifier.dart';
import '../../notifiers/reading_notifier.dart';
import '../../notifiers/reader_settings_notifier.dart';
import '../../notifiers/server_notifier.dart';
import 'widgets/reader_settings_bottom_sheet.dart';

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

  /// 根据背景色获取文字颜色
  Color _getTextColor(String backgroundColor) {
    final colorInt = ReaderSettings.backgroundTextColorValues[backgroundColor];
    return colorInt != null ? Color(colorInt) : Colors.black87;
  }

  /// 根据背景色获取图标颜色（比文字颜色稍暗）
  Color _getIconColor(String backgroundColor) {
    final colorInt = ReaderSettings.backgroundIconColorValues[backgroundColor];
    return colorInt != null ? Color(colorInt) : Colors.grey[600]!;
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
      child: Consumer2<ReadingNotifier, ReaderSettingsNotifier>(
        builder: (context, readingNotifier, settingsNotifier, child) {
          final iconColor = _getIconColor(settingsNotifier.backgroundColor);
          return Scaffold(
            appBar: AppBar(
              backgroundColor: settingsNotifier.backgroundColorValue,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: 40,
              centerTitle: true,
              iconTheme: IconThemeData(color: iconColor),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: '返回',
                onPressed: () async {
                  await _saveProgress();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  tooltip: '阅读设置',
                  onPressed: () => ReaderSettingsBottomSheet.show(context),
                ),
              ],
            ),
            backgroundColor: settingsNotifier.backgroundColorValue,
            body: readingNotifier.isLoading
                ? const Center(child: CircularProgressIndicator())
                : readingNotifier.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(height: 16),
                            Text(readingNotifier.error!),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _loadBook,
                              child: const Text('重试'),
                            ),
                          ],
                        ),
                      )
                    : readingNotifier.chunks.isEmpty
                        ? const Center(child: Text('小说内容为空'))
                        : Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  controller: _scrollController,
                                  itemCount: readingNotifier.chunks.length,
                                  cacheExtent: 2,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        readingNotifier.chunks[index],
                                        style: TextStyle(
                                          fontSize: settingsNotifier.fontSize,
                                          height: 1.8,
                                          color: _getTextColor(
                                            settingsNotifier.backgroundColor,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              // 底部状态栏
                              Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                color: settingsNotifier.backgroundColorValue,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${(_calculateScrollProgress() * 100).toInt()}%',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: iconColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
          );
        },
      ),
    );
  }
}
