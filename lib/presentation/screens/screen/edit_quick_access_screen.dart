import 'package:flutter/material.dart';

class EditQuickAccessScreen extends StatefulWidget {
  const EditQuickAccessScreen({super.key});

  @override
  State<EditQuickAccessScreen> createState() => _EditQuickAccessScreenState();
}

class _EditQuickAccessScreenState extends State<EditQuickAccessScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey[50],
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
            // 👆 hoặc dùng push() nếu bạn muốn thêm vào stack
          },
        ),
      ),
      body: Center(child: Container(child: Text("edit quick access"))),
    );
  }
}
