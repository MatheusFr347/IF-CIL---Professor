import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Card com um número grande e a legenda embaixo (ex.: "86%" / "Presença média").
class IndicadorCard extends StatelessWidget {
  final String valor;
  final String legenda;
  final Color cor;

  /// Conteúdo opcional embaixo da legenda (barra, frase...).
  final Widget? extra;

  const IndicadorCard({
    super.key,
    required this.valor,
    required this.legenda,
    this.cor = Pallete.greenColor,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            legenda,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Pallete.textSecondary),
          ),
          if (extra != null) ...[
            const SizedBox(height: 8),
            extra!,
          ],
        ],
      ),
    );
  }
}

/// Organiza cards em colunas (2 por padrão).
class GradeIndicadores extends StatelessWidget {
  final List<Widget> itens;
  final int colunas;

  const GradeIndicadores({super.key, required this.itens, this.colunas = 2});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < itens.length; i += colunas)
          Padding(
            padding: EdgeInsets.only(
                bottom: i + colunas < itens.length ? AppSizes.gap : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + colunas; j++) ...[
                  if (j > i) const SizedBox(width: AppSizes.gap),
                  Expanded(
                    child: j < itens.length ? itens[j] : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
