import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Card de uma atividade recente (ícone, descrição e "há 2 horas").
/// Usado no Início e na tela "Atividades recentes".
class AtividadeTile extends StatelessWidget {
  final Atividade atividade;

  /// Opcional: o que acontece ao tocar (ex.: abrir a aba Questões).
  final VoidCallback? onTap;

  const AtividadeTile({super.key, required this.atividade, this.onTap});

  IconData get _icone => switch (atividade.tipo) {
        TipoAtividade.questaoAprovada => Icons.check_circle,
        TipoAtividade.questaoCriada => Icons.description,
        TipoAtividade.materialPublicado => Icons.menu_book,
      };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Pallete.greenLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_icone, color: Pallete.greenColor, size: 20),
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  atividade.descricao,
                  style:
                      const TextStyle(fontSize: 15, color: Pallete.textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  tempoRelativo(atividade.data),
                  style: const TextStyle(
                      fontSize: 13, color: Pallete.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
