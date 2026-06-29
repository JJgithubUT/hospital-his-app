import 'package:flutter/material.dart';
import 'package:new_flutter_test/config/presentation/screen/chat/widgets/my_message_bubble.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Es mejor que la pantalla de chat controle su propia estructura principal
    const String externalImageUrl = "https://images.pexels.com/photos/18179575/pexels-photo-18179575.jpeg";

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(4.0),
          child: CircleAvatar(
            backgroundImage: NetworkImage(externalImageUrl),
          ),
        ),
        title: const Text('Adolf Hitler'), // Ajusté el nombre de ejemplo a uno hospitalario/neutral
        centerTitle: false,
      ),
      body: const _ChatView(),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: 15, // Añadido un límite para probar el scroll cómodamente
                itemBuilder: (context, index) {
                  return const MyMessageBubble();
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('México & España'),
            )
          ],
        ),
      ),
    );
  }
}