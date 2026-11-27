import 'package:flutter/material.dart';

/// Número em destaque com legenda embaixo (ex.: "86%" / "presença").
/// Branco por padrão (para fundo verde); passe [cor] para usar em fundo claro.
class ResumoItem extends StatelessWidget {
  final String valor;
  final String legenda;
  final bool temSeta;
  final bool expandido; // seta para cima quando o detalhe está aberto
  final Color cor;

  const ResumoItem({
    super.key,
    required this.valor,
    required this.legenda,
    this.temSeta = false,
    this.expandido = false,
    this.cor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valor,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
            if (temSeta) ...[
              const SizedBox(width: 4),
              Icon(
                expandido ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: cor,
                size: 18,
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          legenda,
          style: TextStyle(fontSize: 12, color: cor.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}
