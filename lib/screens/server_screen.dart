import 'package:flutter/material.dart';

/// 服务器管理页面
class ServerScreen extends StatelessWidget {
  const ServerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.dns, size: 64, color: Colors.deepPurple),
          SizedBox(height: 16),
          Text(
            '服务器管理',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('管理 SMB 服务器连接'),
        ],
      ),
    );
  }
}
