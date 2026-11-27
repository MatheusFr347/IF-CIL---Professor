import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Título de seção com ação opcional à direita e subtítulo opcional embaixo.
///
/// Ex.: `SectionTitle(titulo: 'Mural', acao: 'Ver mural', onAcao: ...)`
class SectionTitle extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final String? acao;
  final VoidCallback? onAcao;

  /// Widget à direita no lugar da ação em texto (ex.: botões de exportar).
  final Widget? trailing;

  const SectionTitle({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acao,
    this.onAcao,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: AppSizes.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _linhaTitulo(),
          if (subtitulo != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitulo!,
              style: const TextStyle(
                fontSize: 14,
                color: Pallete.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _linhaTitulo() {
    return Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Pallete.textColor,
              ),
            ),
          ),
          if (trailing != null) trailing!,
          if (acao != null)
            InkWell(
              onTap: onAcao,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  acao!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Pallete.greenColor,
                  ),
                ),
              ),
            ),
        ],
      );
  }
}
