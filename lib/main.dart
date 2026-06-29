import 'package:flutter/material.dart';
import 'package:new_flutter_test/config/presentation/screen/chat/chat_creen.dart'; 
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
      // Aplicando tu nuevo tema optimizado en rosa
      theme: const AppTheme(selectedColor: AppThemeColor.pink).theme(),
      // Redirigimos directamente a ChatScreen para evitar doble AppBar
      home: const ChatScreen(), 
    );
  }
}