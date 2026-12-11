import 'package:app_ifacil/Professor/aluno_detalhe.dart';
import 'package:app_ifacil/Professor/modelProfessor/aluno_tile.dart';
import 'package:app_ifacil/Professor/modelProfessor/turma_util.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/botoes_exportar.dart';
import 'package:app_ifacil/widgets/card_com_titulo.dart';
import 'package:app_ifacil/widgets/graficos.dart';
import 'package:app_ifacil/widgets/indicador_card.dart';
import 'package:app_ifacil/widgets/section_title.dart';
import 'package:flutter/material.dart';

/// Detalhe de um polo. Recebe os alunos já carregados pela aba Turmas,
/// então não precisa buscar nada de novo.
class PoloDetalhe extends StatelessWidget {
  final Polo polo;
  final List<Aluno> alunos;

  const PoloDetalhe({super.key, required this.polo, required this.alunos});

  void _abrirAluno(BuildContext context, Aluno aluno) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AlunoDetalhe(aluno: aluno)),
      );

  @override
  Widget build(BuildContext context) {
    final nota = media(alunos.map((a) => a.notaMedia));
    final presenca = media(alunos.map((a) => a.presenca));

    return Scaffold(
      appBar: AppBar(title: const Text('Polo')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.padding),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      polo.nome,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Pallete.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      juntar([juntar([polo.dias, polo.horario], ' — '), polo.turno]),
                      style: const TextStyle(color: Pallete.textSecondary),
                    ),
                  ],
                ),
              ),
              const BotoesExportar(),
            ],
          ),
          const SizedBox(height: AppSizes.padding),
          GradeIndicadores(colunas: 3, itens: [
            IndicadorCard(valor: '${alunos.length}', legenda: 'Alunos'),
            IndicadorCard(
              valor: formatarPercentual(presenca),
              legenda: 'Presença',
              cor: corDaPresenca(presenca),
            ),
            IndicadorCard(
              valor: formatarNota(nota),
              legenda: 'Nota média',
              cor: corDaNota(nota),
            ),
          ]),
          const SectionTitle(titulo: 'Desempenho do polo'),
          CardComTitulo(
            titulo: 'Presença por aluno',
            child: GraficoLinha(
              rotulos: [for (final a in alunos) primeiroNome(a.nome)],
              series: [
                SerieLinha('Presença', Pallete.greenColor, [
                  for (final a in alunos) a.presenca * 100,
                ]),
              ],
              formatar: (v) => '${v.round()}% de presença',
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          CardComTitulo(
            titulo: 'Notas por disciplina',
            rodape: 'Toque em uma barra para abrir o aluno.',
            child: GraficoBarras(
              series: seriesDisciplinas,
              grupos: [
                for (final a in alunos)
                  GrupoBarras(
                    primeiroNome(a.nome),
                    notasPorDisciplina([a]),
                    onTap: () => _abrirAluno(context, a),
                  ),
              ],
            ),
          ),
          const SectionTitle(
            titulo: 'Alunos',
            subtitulo: 'Toque para ver os detalhes.',
          ),
          if (alunos.isEmpty)
            const Text(
              'Nenhum aluno neste polo.',
              style: TextStyle(color: Pallete.textSecondary),
            ),
          for (final aluno in alunos)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AlunoTile(
                aluno: aluno,
                onTap: () => _abrirAluno(context, aluno),
              ),
            ),
        ],
      ),
    );
  }
}
