import 'package:flutter/material.dart';



class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {

    String externalImageUrl = "https://images.pexels.com/photos/18179575/pexels-photo-18179575.jpeg";

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(4.0),
          child: CircleAvatar(
            backgroundImage: NetworkImage(externalImageUrl),
          ),
          ),
          title: Text('Adolf Hitler'),
          centerTitle: false,
      ),
    );
  }
}