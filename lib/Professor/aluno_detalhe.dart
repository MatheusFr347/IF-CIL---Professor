import 'package:app_ifacil/Professor/modelProfessor/turma_util.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/avatar_inicial.dart';
import 'package:app_ifacil/widgets/botoes_exportar.dart';
import 'package:app_ifacil/widgets/card_com_titulo.dart';
import 'package:app_ifacil/widgets/graficos.dart';
import 'package:app_ifacil/widgets/indicador_card.dart';
import 'package:flutter/material.dart';

/// Detalhe do aluno: contato, gráfico individual, disciplinas e histórico.
class AlunoDetalhe extends StatefulWidget {
  final Aluno aluno;

  const AlunoDetalhe({super.key, required this.aluno});

  @override
  State<AlunoDetalhe> createState() => _AlunoDetalheState();
}

class _AlunoDetalheState extends State<AlunoDetalhe> {
  late final Future<List<EventoAluno>> _historico =
      professorRepo.historicoDoAluno(widget.aluno.id);

  @override
  Widget build(BuildContext context) {
    final aluno = widget.aluno;
    final nota = aluno.notaMedia;
    const espaco = SizedBox(height: AppSizes.gap);

    return Scaffold(
      appBar: AppBar(title: const Text('Aluno')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.padding),
        children: [
          _Cabecalho(aluno: aluno),
          espaco,
          CardComTitulo(
            titulo: 'Informações de contato',
            child: Column(
              children: [
                _LinhaInfo('E-mail', aluno.email),
                const Divider(height: 1),
                _LinhaInfo('Telefone', aluno.telefone),
                const Divider(height: 1),
                _LinhaInfo(
                  'Data de nascimento',
                  aluno.dataNascimento == null
                      ? ''
                      : formatarData(aluno.dataNascimento!),
                ),
              ],
            ),
          ),
          espaco,
          CardComTitulo(
            titulo: 'Gráfico individual',
            child: GraficoBarras(
              series: const [SerieGrafico('Nota', Pallete.greenColor)],
              grupos: [
                for (final s in seriesDisciplinas)
                  GrupoBarras(s.nome, [aluno.medias[s.nome] ?? 0]),
              ],
            ),
          ),
          espaco,
          GradeIndicadores(itens: [
            IndicadorCard(
              valor: formatarPercentual(aluno.presenca),
              legenda: 'Presença',
              cor: corDaPresenca(aluno.presenca),
              extra: BarraProgresso(
                valor: aluno.presenca,
                cor: corDaPresenca(aluno.presenca),
              ),
            ),
            IndicadorCard(
              valor: formatarNota(nota),
              legenda: 'Média geral',
              cor: corDaNota(nota),
              extra: Text(
                classificarDesempenho(nota),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: corDaNota(nota),
                ),
              ),
            ),
          ]),
          espaco,
          IndicadorCard(
            valor: '${aluno.simuladosFeitos}',
            legenda: aluno.simuladosFeitos == 1
                ? 'Simulado feito'
                : 'Simulados feitos',
            extra: aluno.ultimoSimulado == null
                ? null
                : Text(
                    'Último em ${formatarData(aluno.ultimoSimulado!)}',
                    style: const TextStyle(
                        fontSize: 13, color: Pallete.textSecondary),
                  ),
          ),
          espaco,
          CardComTitulo(
            titulo: 'Desempenho por disciplina',
            child: Column(
              children: [
                for (final s in seriesDisciplinas)
                  _LinhaDisciplina(
                    nome: s.nome,
                    nota: aluno.medias[s.nome] ?? 0,
                    faltas: aluno.faltas[s.nome] ?? 0,
                  ),
              ],
            ),
          ),
          espaco,
          CardComTitulo(
            titulo: 'Histórico de atividades',
            child: FutureBuilder<List<EventoAluno>>(
              future: _historico,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Não foi possível carregar o histórico.',
                    style: TextStyle(color: Pallete.textSecondary),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final eventos = snapshot.data!;
                if (eventos.isEmpty) {
                  return const Text(
                    'Nenhuma atividade registrada.',
                    style: TextStyle(color: Pallete.textSecondary),
                  );
                }
                return Column(
                  children: [for (final e in eventos) _EventoTile(evento: e)],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  final Aluno aluno;

  const _Cabecalho({required this.aluno});

  @override
  Widget build(BuildContext context) {
    const secundario = TextStyle(color: Pallete.textSecondary);
    return AppCard(
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerRight,
            child: BotoesExportar(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              AvatarInicial(nome: aluno.nome, tamanho: 64, preenchido: true),
              const SizedBox(width: AppSizes.padding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aluno.nome,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Pallete.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Matrícula: ${aluno.matricula}', style: secundario),
                    Text(
                      [aluno.poloNome, aluno.poloTurno]
                          .where((t) => t.isNotEmpty)
                          .join(' · '),
                      style: secundario,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Rótulo ........ valor" (vazio vira "—").
class _LinhaInfo extends StatelessWidget {
  final String rotulo;
  final String valor;

  const _LinhaInfo(this.rotulo, this.valor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(rotulo, style: const TextStyle(color: Pallete.textSecondary)),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Text(
              valor.isEmpty ? '—' : valor,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Pallete.textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaDisciplina extends StatelessWidget {
  final String nome;
  final double nota;
  final int faltas;

  const _LinhaDisciplina({
    required this.nome,
    required this.nota,
    required this.faltas,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nome,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Pallete.textColor,
                  ),
                ),
              ),
              Text(
                '$faltas ${faltas == 1 ? 'falta' : 'faltas'}',
                style:
                    const TextStyle(fontSize: 13, color: Pallete.textSecondary),
              ),
              const SizedBox(width: AppSizes.gap),
              Text(
                formatarNota(nota),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: corDaNota(nota),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          BarraProgresso(valor: nota / 10, cor: corDaNota(nota)),
        ],
      ),
    );
  }
}

class _EventoTile extends StatelessWidget {
  final EventoAluno evento;

  const _EventoTile({required this.evento});

  @override
  Widget build(BuildContext context) {
    final (icone, cor) = switch (evento.tipo) {
      TipoEvento.positivo => (Icons.check_circle, Pallete.greenColor),
      TipoEvento.alerta => (Icons.warning_amber_rounded, Pallete.dangerColor),
      TipoEvento.info => (Icons.push_pin_outlined, Pallete.textSecondary),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icone, color: cor, size: 20),
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  evento.descricao,
                  style: const TextStyle(color: Pallete.textColor),
                ),
                const SizedBox(height: 2),
                Text(
                  formatarData(evento.data),
                  style: TextStyle(fontSize: 13, color: cor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
