import 'package:app_ifacil/Professor/modelProfessor/letra_alternativa.dart';
import 'package:app_ifacil/Professor/nova_questao.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/bg_button.dart';
import 'package:app_ifacil/widgets/confirmar.dart';
import 'package:app_ifacil/widgets/etiqueta.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:flutter/material.dart';

/// O que o professor escolheu fazer na folha de detalhe da questão.
enum _AcaoQuestao { editar, reenviar, excluir, solicitarExclusao }

/// Aba Questões do professor: lista com filtro por status.
class Questoes extends StatefulWidget {
  const Questoes({super.key});

  @override
  State<Questoes> createState() => _QuestoesState();
}

class _QuestoesState extends State<Questoes> {
  // Criado uma vez: a lista se atualiza sozinha quando algo muda.
  late final Stream<List<Questao>> _questoes = professorRepo.minhasQuestoes();
  StatusQuestao? _filtro; // null = todas

  @override
  Widget build(BuildContext context) {
    // Scaffold interno só para o botão flutuante desta aba.
    return Scaffold(
      // Branco com borda verde e sombra: destaca sem pesar a tela.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NovaQuestao.abrir(context),
        backgroundColor: Pallete.backgroundColor,
        foregroundColor: Pallete.greenColor,
        elevation: 6,
        shape: const StadiumBorder(
          side: BorderSide(color: Pallete.greenColor, width: 2),
        ),
        icon: const Icon(Icons.add),
        label: const Text(
          'Nova questão',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<List<Questao>>(
        stream: _questoes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Não foi possível carregar as questões.',
                style: TextStyle(color: Pallete.textSecondary),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _lista(snapshot.data!);
        },
      ),
    );
  }

  Widget _lista(List<Questao> todas) {
    int contar(StatusQuestao s) => todas.where((q) => q.status == s).length;
    final visiveis = _filtro == null
        ? todas
        : todas.where((q) => q.status == _filtro).toList();

    return ListView(
      // Espaço no fim para o botão flutuante não cobrir o último card.
      padding: const EdgeInsets.fromLTRB(
          AppSizes.padding, AppSizes.padding, AppSizes.padding, 96),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chipFiltro('Todas', null, todas.length),
            for (final s in StatusQuestao.values)
              _chipFiltro(s.rotulo, s, contar(s)),
          ],
        ),
        const SizedBox(height: AppSizes.padding),
        if (visiveis.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Text(
              _filtro == null
                  ? 'Você ainda não criou questões.\nToque em "Nova questão" para começar.'
                  : 'Nenhuma questão com este status.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Pallete.textSecondary),
            ),
          ),
        for (final q in visiveis)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _QuestaoCard(questao: q, onTap: () => _abrirDetalhe(q)),
          ),
      ],
    );
  }

  Widget _chipFiltro(String rotulo, StatusQuestao? status, int total) {
    final selecionado = _filtro == status;
    return ChoiceChip(
      label: Text('$rotulo ($total)'),
      selected: selecionado,
      labelStyle: TextStyle(
        color: selecionado ? Pallete.greenColor : Pallete.textColor,
        fontWeight: selecionado ? FontWeight.w600 : FontWeight.normal,
      ),
      onSelected: (_) => setState(() => _filtro = status),
    );
  }

  /// Abre a folha de detalhe e executa a ação escolhida.
  Future<void> _abrirDetalhe(Questao q) async {
    final acao = await showModalBottomSheet<_AcaoQuestao>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Pallete.backgroundColor,
      builder: (_) => _DetalheQuestao(questao: q),
    );
    if (acao == null || !mounted) return;

    switch (acao) {
      case _AcaoQuestao.editar:
        await NovaQuestao.abrir(context, questao: q);
      case _AcaoQuestao.reenviar:
        await _executar(
          () => professorRepo.reenviarQuestao(q.id),
          'Questão reenviada para revisão',
        );
      case _AcaoQuestao.excluir:
        final ok = await confirmar(
          context,
          titulo: 'Excluir questão?',
          mensagem: 'Esta ação não pode ser desfeita.',
          textoConfirmar: 'Excluir',
          perigoso: true,
        );
        if (ok) {
          await _executar(
            () => professorRepo.excluirQuestao(q.id),
            'Questão excluída',
          );
        }
      case _AcaoQuestao.solicitarExclusao:
        final ok = await confirmar(
          context,
          titulo: 'Solicitar exclusão?',
          mensagem: 'A questão já está no banco de simulados. '
              'O admin vai analisar o pedido antes de removê-la.',
          textoConfirmar: 'Solicitar',
          perigoso: true,
        );
        if (ok) {
          await _executar(
            () => professorRepo.solicitarExclusao(q.id),
            'Pedido de exclusão enviado ao admin',
          );
        }
    }
  }

  /// Roda uma ação no repositório e mostra sucesso ou erro.
  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      if (mounted) mostrarAviso(context, sucesso);
    } catch (_) {
      if (mounted) mostrarAviso(context, 'Não foi possível concluir. Tente de novo.');
    }
  }
}

/// Texto e cor da etiqueta de situação.
(String, Color) _etiquetaDe(Questao q) {
  if (q.exclusaoSolicitada) return ('Exclusão solicitada', Pallete.dangerColor);
  return switch (q.status) {
    StatusQuestao.emRevisao => (q.status.rotulo, Pallete.warningColor),
    StatusQuestao.aprovada => (q.status.rotulo, Pallete.greenColor),
    StatusQuestao.recusada => (q.status.rotulo, Pallete.dangerColor),
  };
}

Widget _etiqueta(Questao q) {
  final (texto, cor) = _etiquetaDe(q);
  return Etiqueta(texto: texto, cor: cor);
}

/// "Matemática · Equações do 2º grau · Médio"
String _resumo(Questao q) =>
    '${q.disciplina} · ${q.assunto} · ${q.nivel.rotulo}';

String _motivo(Questao q) => q.motivoRecusa.isEmpty
    ? 'O revisor não informou o motivo.'
    : q.motivoRecusa;

class _QuestaoCard extends StatelessWidget {
  final Questao questao;
  final VoidCallback onTap;

  const _QuestaoCard({required this.questao, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _resumo(questao),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: Pallete.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              _etiqueta(questao),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            questao.enunciado,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, color: Pallete.textColor),
          ),
          if (questao.status == StatusQuestao.recusada) ...[
            const SizedBox(height: 6),
            Text(
              'Motivo: ${_motivo(questao)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Pallete.dangerColor),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            [
              tempoRelativo(questao.criadaEm),
              ...questao.tags.map((t) => '#$t'),
            ].join('   '),
            style: const TextStyle(fontSize: 12, color: Pallete.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Folha que sobe de baixo com a questão completa e as ações.
/// Ela só devolve a ação escolhida; quem executa é a lista.
class _DetalheQuestao extends StatelessWidget {
  final Questao questao;

  const _DetalheQuestao({required this.questao});

  @override
  Widget build(BuildContext context) {
    final recusada = questao.status == StatusQuestao.recusada;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.padding, 0, AppSizes.padding, AppSizes.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _etiqueta(questao),
            const SizedBox(height: 8),
            Text(
              _resumo(questao),
              style:
                  const TextStyle(fontSize: 13, color: Pallete.textSecondary),
            ),
            if (recusada) ...[
              const SizedBox(height: AppSizes.gap),
              _MotivoRecusa(texto: _motivo(questao)),
            ],
            const SizedBox(height: AppSizes.gap),
            Text(
              questao.enunciado,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Pallete.textColor,
              ),
            ),
            const SizedBox(height: AppSizes.padding),
            for (var i = 0; i < questao.alternativas.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    LetraAlternativa(
                      indice: i,
                      correta: i == questao.indiceCorreta,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        questao.alternativas[i],
                        style: const TextStyle(
                            fontSize: 15, color: Pallete.textColor),
                      ),
                    ),
                  ],
                ),
              ),
            if (questao.explicacao.isNotEmpty) ...[
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explicação',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Pallete.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      questao.explicacao,
                      style: const TextStyle(color: Pallete.textColor),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 32),
            ..._acoes(context, recusada),
          ],
        ),
      ),
    );
  }

  List<Widget> _acoes(BuildContext context, bool recusada) {
    void escolher(_AcaoQuestao acao) => Navigator.pop(context, acao);
    final editar = BgButton(
      label: 'Editar',
      horizontalPadding: 16,
      onPressed: () => escolher(_AcaoQuestao.editar),
    );

    return [
      // Recusada: editar ou reenviar como está. Outras: só editar.
      if (recusada)
        Row(
          children: [
            Expanded(child: editar),
            const SizedBox(width: AppSizes.gap),
            Expanded(
              child: Greenbutton(
                label: 'Reenviar',
                horizontalPadding: 16,
                onPressed: () => escolher(_AcaoQuestao.reenviar),
              ),
            ),
          ],
        )
      else
        SizedBox(width: double.infinity, child: editar),
      const SizedBox(height: 8),
      const Text(
        'Ao editar, a questão volta para revisão.',
        style: TextStyle(fontSize: 13, color: Pallete.textSecondary),
      ),
      const SizedBox(height: 8),
      // Aprovada: só pode pedir exclusão ao admin. Demais: exclui direto.
      if (questao.status != StatusQuestao.aprovada)
        _botaoPerigo(
          'Excluir questão',
          () => escolher(_AcaoQuestao.excluir),
        )
      else if (questao.exclusaoSolicitada)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(Icons.hourglass_top, size: 18, color: Pallete.textSecondary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Exclusão solicitada. Aguardando o admin.',
                  style: TextStyle(color: Pallete.textSecondary),
                ),
              ),
            ],
          ),
        )
      else
        _botaoPerigo(
          'Solicitar exclusão',
          () => escolher(_AcaoQuestao.solicitarExclusao),
        ),
    ];
  }

  Widget _botaoPerigo(String texto, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: Pallete.dangerColor),
      icon: const Icon(Icons.delete_outline),
      label: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _MotivoRecusa extends StatelessWidget {
  final String texto;

  const _MotivoRecusa({required this.texto});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: Pallete.dangerColor.withValues(alpha: 0.08),
      padding: const EdgeInsets.all(AppSizes.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Pallete.dangerColor),
              SizedBox(width: 6),
              Text(
                'Motivo da recusa',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Pallete.dangerColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(texto, style: const TextStyle(color: Pallete.textColor)),
        ],
      ),
    );
  }
}
