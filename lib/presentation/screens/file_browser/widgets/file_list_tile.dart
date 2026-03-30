import 'package:flutter/material.dart';
import '../../../../domain/entities/smb_file.dart';

/// 文件列表项部件
class FileListTile extends StatelessWidget {
  final SmbFile file;
  final VoidCallback onTap;

  const FileListTile({
    super.key,
    required this.file,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: file.isDirectory
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          file.isDirectory ? Icons.folder : Icons.insert_drive_file,
          color: file.isDirectory
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        file.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: file.isFile
          ? Text(
              file.sizeFormatted,
              style: theme.textTheme.bodySmall,
            )
          : null,
      trailing: file.isDirectory
          ? Icon(
              Icons.chevron_right,
              color: colorScheme.onSurfaceVariant,
            )
          : null,
      onTap: onTap,
    );
  }
}
