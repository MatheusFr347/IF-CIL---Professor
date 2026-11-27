import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Card com título e rodapé opcional (gráficos, contato, histórico...).
class CardComTitulo extends StatelessWidget {
  final String titulo;
  final Widget child;
  final String? rodape;

  const CardComTitulo({
    super.key,
    required this.titulo,
    required this.child,
    this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Pallete.textColor,
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          child,
          if (rodape != null) ...[
            const SizedBox(height: 8),
            Text(
              rodape!,
              style:
                  const TextStyle(fontSize: 12, color: Pallete.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
