import 'package:flutter/material.dart';

/// 服务器表单部件
class ServerForm extends StatefulWidget {
  final String? initialName;
  final String? initialHost;
  final int? initialPort;
  final String? initialUsername;
  final String? initialPassword;
  final String? initialShareName;
  final void Function(String name, String host, int port, String username,
      String? password, String shareName) onSubmit;
  final void Function(String name, String host, int port, String username,
      String? password, String shareName) onTestConnection;

  const ServerForm({
    super.key,
    this.initialName,
    this.initialHost,
    this.initialPort,
    this.initialUsername,
    this.initialPassword,
    this.initialShareName,
    required this.onSubmit,
    required this.onTestConnection,
  });

  @override
  State<ServerForm> createState() => _ServerFormState();
}

class _ServerFormState extends State<ServerForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _shareNameController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _hostController = TextEditingController(text: widget.initialHost);
    _portController =
        TextEditingController(text: widget.initialPort?.toString() ?? '445');
    _usernameController = TextEditingController(text: widget.initialUsername);
    _passwordController = TextEditingController(text: widget.initialPassword);
    _shareNameController = TextEditingController(text: widget.initialShareName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _shareNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '服务器名称',
              hintText: '例如：我的NAS',
              prefixIcon: Icon(Icons.label_outline),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '请输入服务器名称';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _hostController,
            decoration: const InputDecoration(
              labelText: '主机地址',
              hintText: '例如：192.168.1.100 或 nas.example.com',
              prefixIcon: Icon(Icons.computer),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.url,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '请输入主机地址';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: '端口',
              hintText: '默认：445',
              prefixIcon: Icon(Icons.numbers),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final port = int.tryParse(value);
                if (port == null || port < 1 || port > 65535) {
                  return '端口号无效';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: '用户名',
              hintText: '例如：admin',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '请输入用户名';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            decoration: InputDecoration(
              labelText: '密码',
              hintText: '可选',
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _shareNameController,
            decoration: const InputDecoration(
              labelText: '共享名称',
              hintText: '可选，例如：shared',
              prefixIcon: Icon(Icons.folder_outlined),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _onTestConnection,
            icon: const Icon(Icons.wifi_find),
            label: const Text('测试连接'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _onSubmit,
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _onSubmit() {
    if (_formKey.currentState!.validate()) {
      widget.onSubmit(
        _nameController.text.trim(),
        _hostController.text.trim(),
        int.tryParse(_portController.text) ?? 445,
        _usernameController.text.trim(),
        _passwordController.text.isEmpty
            ? null
            : _passwordController.text,
        _shareNameController.text.trim(),
      );
    }
  }

  void _onTestConnection() {
    if (_formKey.currentState!.validate()) {
      widget.onTestConnection(
        _nameController.text.trim(),
        _hostController.text.trim(),
        int.tryParse(_portController.text) ?? 445,
        _usernameController.text.trim(),
        _passwordController.text.isEmpty
            ? null
            : _passwordController.text,
        _shareNameController.text.trim(),
      );
    }
  }
}
