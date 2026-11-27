import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Conteúdo provisório para abas que ainda não foram desenvolvidas.
class EmBreve extends StatelessWidget {
  final String titulo;
  final IconData icone;

  const EmBreve({super.key, required this.titulo, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: Pallete.borderColor),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Pallete.textColor,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Em construção',
              style: TextStyle(color: Pallete.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
