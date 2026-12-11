import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/avatar_inicial.dart';
import 'package:flutter/material.dart';

/// Linha de aluno: inicial, nome, polo · matrícula, nota e presença coloridas.
class AlunoTile extends StatelessWidget {
  final Aluno aluno;
  final VoidCallback? onTap;

  const AlunoTile({super.key, required this.aluno, this.onTap});

  @override
  Widget build(BuildContext context) {
    final nota = aluno.notaMedia;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.gap),
      child: Row(
        children: [
          AvatarInicial(nome: aluno.nome, tamanho: 44),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aluno.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Pallete.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  juntar([aluno.poloNome, aluno.matricula]),
                  style: const TextStyle(
                      fontSize: 13, color: Pallete.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatarNota(nota),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: corDaNota(nota),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatarPercentual(aluno.presenca)} presença',
                style: TextStyle(
                  fontSize: 12,
                  color: corDaPresenca(aluno.presenca),
                ),
              ),
            ],
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Pallete.textSecondary),
          ],
        ],
      ),
    );
  }
}
