import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/reader_settings.dart';
import '../../../notifiers/reader_settings_notifier.dart';
import '../../../notifiers/reading_notifier.dart';
import '../../../notifiers/bookshelf_notifier.dart';
import '../../../notifiers/server_notifier.dart';

/// 阅读设置底部面板
class ReaderSettingsBottomSheet extends StatelessWidget {
  const ReaderSettingsBottomSheet({super.key});

  /// 显示设置面板
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const ReaderSettingsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 拖动条
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 字体大小设置
            _FontSizeSetting(),
            const SizedBox(height: 24),

            // 背景色设置
            _BackgroundColorSetting(),
            const SizedBox(height: 24),

            // 编码设置
            _EncodingSetting(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// 字体大小设置组件
class _FontSizeSetting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '字体大小',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Consumer<ReaderSettingsNotifier>(
          builder: (context, notifier, _) {
            return Row(
              children: [
                // 减小按钮
                IconButton.outlined(
                  onPressed: notifier.fontSize > ReaderSettings.minFontSize
                      ? () => notifier.decreaseFontSize()
                      : null,
                  icon: const Icon(Icons.text_decrease),
                  tooltip: '减小字体',
                ),
                const SizedBox(width: 16),

                // 滑块
                Expanded(
                  child: Slider(
                    value: notifier.fontSize,
                    min: ReaderSettings.minFontSize,
                    max: ReaderSettings.maxFontSize,
                    divisions: (ReaderSettings.maxFontSize -
                            ReaderSettings.minFontSize)
                        .toInt(),
                    onChanged: (value) => notifier.setFontSize(value),
                  ),
                ),
                const SizedBox(width: 16),

                // 增加按钮
                IconButton.outlined(
                  onPressed: notifier.fontSize < ReaderSettings.maxFontSize
                      ? () => notifier.increaseFontSize()
                      : null,
                  icon: const Icon(Icons.text_increase),
                  tooltip: '增大字体',
                ),
                const SizedBox(width: 8),

                // 当前值显示
                SizedBox(
                  width: 32,
                  child: Text(
                    '${notifier.fontSize.toInt()}',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            );
          },
        ),
        // 最小/最大提示
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ReaderSettings.minFontSize.toInt()}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
              Text(
                '${ReaderSettings.maxFontSize.toInt()}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 背景色设置组件
class _BackgroundColorSetting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '背景颜色',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Consumer<ReaderSettingsNotifier>(
          builder: (context, notifier, _) {
            return Row(
              children: ReaderSettings.supportedBackgroundColors.map((color) {
                final isSelected = notifier.backgroundColor == color;
                final colorValue = Color(
                  ReaderSettings.backgroundColorValues[color] ?? 0xFFFFFFFF,
                );
                final label = ReaderSettings.backgroundColorLabels[color] ?? color;

                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: _ColorOption(
                    label: label,
                    color: colorValue,
                    isSelected: isSelected,
                    onTap: () => notifier.setBackgroundColor(color),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// 颜色选项组件
class _ColorOption extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
          ),
        ],
      ),
    );
  }
}

/// 编码设置组件
class _EncodingSetting extends StatefulWidget {
  const _EncodingSetting();

  @override
  State<_EncodingSetting> createState() => _EncodingSettingState();
}

class _EncodingSettingState extends State<_EncodingSetting> {
  bool _isReloading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '文件编码',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Consumer<ReadingNotifier>(
          builder: (context, readingNotifier, _) {
            final book = readingNotifier.book;
            if (book == null) {
              return const SizedBox.shrink();
            }

            final currentEncoding = book.encoding;

            return Row(
              children: [
                Expanded(
                  child: _EncodingOption(
                    label: 'UTF-8',
                    isSelected: currentEncoding == 'utf-8',
                    isLoading: _isReloading,
                    onTap: _isReloading
                        ? null
                        : () => _changeEncoding(context, book, 'utf-8'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _EncodingOption(
                    label: 'GBK',
                    isSelected: currentEncoding == 'gbk',
                    isLoading: _isReloading,
                    onTap: _isReloading
                        ? null
                        : () => _changeEncoding(context, book, 'gbk'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _changeEncoding(
    BuildContext context,
    dynamic book,
    String encoding,
  ) async {
    if (!mounted) return;

    setState(() => _isReloading = true);

    // 在 async gap 之前获取所有需要的 notifier
    final bookshelfNotifier = context.read<BookshelfNotifier>();
    final serverNotifier = context.read<ServerNotifier>();
    final readingNotifier = context.read<ReadingNotifier>();

    try {
      await bookshelfNotifier.updateBookEncoding(book.id, encoding);

      if (!mounted) return;
      await readingNotifier.loadBook(
        book.copyWith(encoding: encoding),
        serverNotifier.servers,
      );
    } finally {
      if (mounted) {
        setState(() => _isReloading = false);
      }
    }
  }
}

/// 编码选项组件
class _EncodingOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isLoading;
  final VoidCallback? onTap;

  const _EncodingOption({
    required this.label,
    required this.isSelected,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              : Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : null,
                      ),
                ),
        ),
      ),
    );
  }
}
