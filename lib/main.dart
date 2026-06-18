import 'package:flutter/material.dart';
import 'package:new_flutter_test/chat/chat_creen.dart'; // Tu import del chat
import 'package:new_flutter_test/themes/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hospital HIS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme(selectedColor: AppThemeColor.pink).theme(),
      home: const MyHomePage(title: 'Panel Hospital HIS'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.primary,
        title: Text(title, style: TextStyle(color: colors.onPrimary)),
        iconTheme: IconThemeData(color: colors.onPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
          16.0,
        ), // Añade 16 píxeles de espacio alrededor
        child: const ChatScreen(),
      ),
    );
  }
}
