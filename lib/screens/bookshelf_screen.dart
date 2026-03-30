import 'package:flutter/material.dart';

/// 书架管理页面
class BookshelfScreen extends StatelessWidget {
  const BookshelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books, size: 64, color: Colors.deepPurple),
          SizedBox(height: 16),
          Text(
            '书架管理',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('管理您的电子书书架'),
        ],
      ),
    );
  }
}
