import 'dart:async'; // .wait em grupo de Futures

import 'package:app_ifacil/Professor/aluno_detalhe.dart';
import 'package:app_ifacil/Professor/modelProfessor/aluno_tile.dart';
import 'package:app_ifacil/Professor/modelProfessor/turma_util.dart';
import 'package:app_ifacil/Professor/polo_detalhe.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/botoes_exportar.dart';
import 'package:app_ifacil/widgets/card_com_titulo.dart';
import 'package:app_ifacil/widgets/etiqueta.dart';
import 'package:app_ifacil/widgets/graficos.dart';
import 'package:app_ifacil/widgets/indicador_card.dart';
import 'package:app_ifacil/widgets/section_title.dart';
import 'package:flutter/material.dart';

typedef _DadosTurmas = ({
  List<Polo> polos,
  List<Aluno> alunos,
  List<DesempenhoMensal> evolucao,
});

/// Aba Turmas: desempenho geral, gráficos, alunos em atenção, polos e alunos.
class Turmas extends StatefulWidget {
  const Turmas({super.key});

  @override
  State<Turmas> createState() => _TurmasState();
}

class _TurmasState extends State<Turmas> {
  late Future<_DadosTurmas> _dados = _carregar();

  Future<_DadosTurmas> _carregar() async {
    final (polos, alunos, evolucao) = await (
      professorRepo.polos(),
      professorRepo.alunos(),
      professorRepo.evolucao(),
    ).wait;
    return (polos: polos, alunos: alunos, evolucao: evolucao);
  }

  Future<void> _atualizar() async {
    final novo = _carregar();
    setState(() => _dados = novo);
    await novo;
  }

  void _abrir(Widget tela) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => tela));

  void _abrirPolo(Polo polo, List<Aluno> alunos) => _abrir(PoloDetalhe(
        polo: polo,
        alunos: alunos.where((a) => a.poloId == polo.id).toList(),
      ));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DadosTurmas>(
      future: _dados,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: _atualizar,
              child: const Text('Não foi possível carregar. Tentar de novo'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: _atualizar,
          child: _conteudo(snapshot.data!),
        );
      },
    );
  }

  Widget _conteudo(_DadosTurmas dados) {
    final alunos = dados.alunos;
    final presenca = media(alunos.map((a) => a.presenca));
    final nota = media(alunos.map((a) => a.notaMedia));

    Widget espaco(Widget filho) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: filho,
        );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
          AppSizes.padding, 0, AppSizes.padding, AppSizes.padding),
      children: [
        const SectionTitle(
          titulo: 'Desempenho geral',
          trailing: BotoesExportar(),
        ),
        GradeIndicadores(itens: [
          IndicadorCard(
            valor: formatarPercentual(presenca),
            legenda: 'Presença média',
            cor: corDaPresenca(presenca),
          ),
          IndicadorCard(
            valor: formatarNota(nota),
            legenda: 'Nota média geral',
            cor: corDaNota(nota),
          ),
          for (final serie in seriesDisciplinas)
            IndicadorCard(
              valor: formatarNota(mediaDisciplina(alunos, serie.nome)),
              legenda: 'Média ${serie.nome}',
              cor: corDaNota(mediaDisciplina(alunos, serie.nome)),
            ),
        ]),
        const SectionTitle(titulo: 'Gráficos de desempenho'),
        _EvolucaoCard(polos: dados.polos, evolucao: dados.evolucao),
        const SizedBox(height: AppSizes.gap),
        CardComTitulo(
          titulo: 'Notas por polo',
          rodape: 'Toque em uma barra para abrir o polo.',
          child: GraficoBarras(
            series: seriesDisciplinas,
            grupos: [
              for (final polo in dados.polos)
                GrupoBarras(
                  polo.nome,
                  notasPorDisciplina(
                      alunos.where((a) => a.poloId == polo.id)),
                  onTap: () => _abrirPolo(polo, alunos),
                ),
            ],
          ),
        ),
        SectionTitle(
          titulo: 'Polos',
          subtitulo: '${dados.polos.length} polos ativos',
        ),
        for (final polo in dados.polos)
          espaco(_PoloCard(
            polo: polo,
            alunos: alunos.where((a) => a.poloId == polo.id).toList(),
            onTap: () => _abrirPolo(polo, alunos),
          )),
        const SectionTitle(
          titulo: 'Alunos',
          subtitulo: 'Toque para ver os detalhes.',
        ),
        for (final aluno in alunos)
          espaco(AlunoTile(
            aluno: aluno,
            onTap: () => _abrir(AlunoDetalhe(aluno: aluno)),
          )),
      ],
    );
  }
}

/// Evolução mês a mês com uma linha por polo, alternando entre presença
/// e média (uma medida por vez deixa a escala clara).
class _EvolucaoCard extends StatefulWidget {
  final List<Polo> polos;
  final List<DesempenhoMensal> evolucao;

  const _EvolucaoCard({required this.polos, required this.evolucao});

  @override
  State<_EvolucaoCard> createState() => _EvolucaoCardState();
}

class _EvolucaoCardState extends State<_EvolucaoCard> {
  bool _mostrarMedia = false;

  @override
  Widget build(BuildContext context) {
    // Meses na ordem em que aparecem nos dados (sem repetir).
    final meses = {for (final m in widget.evolucao) m.mes}.toList();
    double valor(DesempenhoMensal m) =>
        _mostrarMedia ? m.nota : m.presenca * 100;

    final series = [
      for (final (i, polo) in widget.polos.indexed)
        SerieLinha(polo.nome, corDoPolo(i), [
          for (final mes in meses)
            for (final m in widget.evolucao)
              if (m.poloId == polo.id && m.mes == mes) valor(m),
        ]),
    ];

    return CardComTitulo(
      titulo: 'Evolução por polo',
      rodape: _mostrarMedia
          ? 'Média das notas de 0 a 10, mês a mês.'
          : 'Presença média (%) dos alunos, mês a mês.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final (rotulo, ehMedia) in [
                ('Presença', false),
                ('Média', true),
              ])
                ChoiceChip(
                  label: Text(rotulo),
                  selected: _mostrarMedia == ehMedia,
                  onSelected: (_) => setState(() => _mostrarMedia = ehMedia),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.gap),
          GraficoLinha(
            // Chave muda com a medida: limpa o ponto selecionado ao trocar.
            key: ValueKey(_mostrarMedia),
            rotulos: meses,
            series: series,
            maximo: _mostrarMedia ? 10 : 100,
            formatar: _mostrarMedia
                ? formatarNota
                : (v) => '${v.round()}%',
          ),
        ],
      ),
    );
  }
}

class _PoloCard extends StatelessWidget {
  final Polo polo;
  final List<Aluno> alunos;
  final VoidCallback onTap;

  const _PoloCard({
    required this.polo,
    required this.alunos,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final presenca = media(alunos.map((a) => a.presenca));
    final nota = media(alunos.map((a) => a.notaMedia));
    const secundario = TextStyle(fontSize: 13, color: Pallete.textSecondary);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        polo.nome,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Pallete.textColor,
                        ),
                      ),
                    ),
                    if (polo.turno.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Etiqueta(texto: polo.turno, cor: Pallete.greenColor),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  juntar([
                    '${alunos.length} ${alunos.length == 1 ? 'aluno' : 'alunos'}',
                    juntar([polo.dias, polo.horario], ' — '),
                  ]),
                  style: secundario,
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(children: [
                    const TextSpan(text: 'Presença '),
                    TextSpan(
                      text: formatarPercentual(presenca),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: corDaPresenca(presenca),
                      ),
                    ),
                    const TextSpan(text: '  ·  Nota '),
                    TextSpan(
                      text: formatarNota(nota),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: corDaNota(nota),
                      ),
                    ),
                  ]),
                  style: secundario,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Pallete.textSecondary),
        ],
      ),
    );
  }
}
