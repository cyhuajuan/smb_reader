import 'dart:convert';

/// SMB服务器实体
class Server {
  final String id;
  final String name;
  final String host;
  final int port;
  final String username;
  final String? password;
  final String shareName;

  const Server({
    required this.id,
    required this.name,
    required this.host,
    this.port = 445,
    required this.username,
    this.password,
    required this.shareName,
  });

  Server copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? username,
    String? password,
    String? shareName,
  }) {
    return Server(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      shareName: shareName ?? this.shareName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
      'shareName': shareName,
    };
  }

  factory Server.fromJson(Map<String, dynamic> json) {
    return Server(
      id: json['id'] as String,
      name: json['name'] as String,
      host: json['host'] as String,
      port: json['port'] as int? ?? 445,
      username: json['username'] as String,
      password: json['password'] as String?,
      shareName: json['shareName'] as String,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Server.fromJsonString(String jsonString) {
    return Server.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Server &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
