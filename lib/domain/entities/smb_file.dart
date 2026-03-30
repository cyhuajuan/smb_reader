/// SMB文件类型枚举
enum SmbFileType {
  file,
  directory,
}

/// SMB文件/文件夹实体
class SmbFile {
  final String name;
  final String path;
  final SmbFileType type;
  final int? size;
  final DateTime? modifiedTime;

  const SmbFile({
    required this.name,
    required this.path,
    required this.type,
    this.size,
    this.modifiedTime,
  });

  bool get isDirectory => type == SmbFileType.directory;
  bool get isFile => type == SmbFileType.file;

  String get sizeFormatted {
    if (size == null) return '';
    if (size! < 1024) return '$size B';
    if (size! < 1024 * 1024) return '${(size! / 1024).toStringAsFixed(1)} KB';
    if (size! < 1024 * 1024 * 1024) {
      return '${(size! / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size! / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
