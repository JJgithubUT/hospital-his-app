import 'package:flutter/material.dart';

class HerMessageBubble extends StatelessWidget {
  const HerMessageBubble({super.key});

  @override
  Widget build(BuildContext context) {
    // Cambiado a minúscula para evitar conflictos con la clase original Colors
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Alinea los mensajes de ella a la izquierda
      children: [
        Container(
          decoration: BoxDecoration(
            // Usamos un color secundario o grisáceo para diferenciarlo del tuyo
            color: colors.secondaryContainer, 
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              'Hola! Este es un mensaje de ella.',
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}