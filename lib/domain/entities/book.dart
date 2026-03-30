import 'dart:convert';

/// 小说实体
class Book {
  final String id;
  final String name;
  final String serverId;
  final String serverName;
  final String serverHost;
  final String shareName;
  final String filePath;
  final int? fileSize;
  final DateTime createdAt;
  final DateTime? lastReadAt;
  final double readingProgress;
  final String encoding;

  const Book({
    required this.id,
    required this.name,
    required this.serverId,
    required this.serverName,
    required this.serverHost,
    required this.shareName,
    required this.filePath,
    this.fileSize,
    required this.createdAt,
    this.lastReadAt,
    this.readingProgress = 0.0,
    this.encoding = 'utf-8',
  });

  Book copyWith({
    String? id,
    String? name,
    String? serverId,
    String? serverName,
    String? serverHost,
    String? shareName,
    String? filePath,
    int? fileSize,
    DateTime? createdAt,
    DateTime? lastReadAt,
    double? readingProgress,
    String? encoding,
  }) {
    return Book(
      id: id ?? this.id,
      name: name ?? this.name,
      serverId: serverId ?? this.serverId,
      serverName: serverName ?? this.serverName,
      serverHost: serverHost ?? this.serverHost,
      shareName: shareName ?? this.shareName,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      readingProgress: readingProgress ?? this.readingProgress,
      encoding: encoding ?? this.encoding,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'serverId': serverId,
      'serverName': serverName,
      'serverHost': serverHost,
      'shareName': shareName,
      'filePath': filePath,
      'fileSize': fileSize,
      'createdAt': createdAt.toIso8601String(),
      'lastReadAt': lastReadAt?.toIso8601String(),
      'readingProgress': readingProgress,
      'encoding': encoding,
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      name: json['name'] as String,
      serverId: json['serverId'] as String,
      serverName: json['serverName'] as String,
      serverHost: json['serverHost'] as String,
      shareName: json['shareName'] as String,
      filePath: json['filePath'] as String,
      fileSize: json['fileSize'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastReadAt: json['lastReadAt'] != null
          ? DateTime.parse(json['lastReadAt'] as String)
          : null,
      readingProgress:
          (json['readingProgress'] as num?)?.toDouble() ?? 0.0,
      encoding: json['encoding'] as String? ?? 'utf-8',
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Book.fromJsonString(String jsonString) {
    return Book.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
