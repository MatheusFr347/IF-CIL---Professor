import 'dart:async'; // .wait em grupo de Futures

import 'package:app_ifacil/Professor/modelProfessor/bottonNavBar.dart';
import 'package:app_ifacil/Professor/modelProfessor/buildActionCard.dart';
import 'package:app_ifacil/Professor/modelProfessor/resumoitem.dart';
import 'package:app_ifacil/Professor/nova_questao.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/models/post_mural.dart';
import 'package:app_ifacil/models/resumo_turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/section_title.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:flutter/material.dart';

/// Tudo o que o Início precisa, carregado de uma vez.
typedef _DadosInicio = ({
  ResumoTurma resumo,
  PostMural? post,
  List<Atividade> atividades,
});

/// Aba Início do professor.
class DashboardInicial extends StatefulWidget {
  /// Troca de aba na ProfessorHome (use os índices de [Bottonnavbar]).
  final ValueChanged<int> onIrPara;

  const DashboardInicial({super.key, required this.onIrPara});

  @override
  State<DashboardInicial> createState() => _DashboardInicialState();
}

class _DashboardInicialState extends State<DashboardInicial> {
  late Future<_DadosInicio> _dados;
  // Busca o nome uma vez só (não repete a cada rebuild da tela).
  late final Future<String?> _nome = AuthService().nomeAtual();

  @override
  void initState() {
    super.initState();
    _dados = _carregar();
  }

  // As três buscas rodam em paralelo.
  Future<_DadosInicio> _carregar() async {
    final (resumo, post, atividades) = await (
      professorRepo.resumoTurma(),
      professorRepo.ultimoPost(),
      professorRepo.atividadesRecentes(),
    ).wait;
    return (resumo: resumo, post: post, atividades: atividades);
  }

  // Puxar para baixo atualiza (mantendo os dados antigos na tela enquanto isso).
  Future<void> _atualizar() async {
    final novo = _carregar();
    setState(() => _dados = novo);
    await novo;
  }

  // Abre o formulário; se enviou, recarrega para mostrar a nova atividade.
  Future<void> _novaQuestao() async {
    final enviada = await NovaQuestao.abrir(context);
    if (enviada && mounted) await _atualizar();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _atualizar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.padding),
        children: [
          FutureBuilder<String?>(
            future: _nome,
            builder: (context, snap) => Text(
              saudacao(snap.data),
              style: const TextStyle(fontSize: 15, color: Pallete.textSecondary),
          ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Organizando os materiais?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Pallete.textColor,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Buildactioncard(
                  icon: Icons.add,
                  label: 'Nova questão',
                  onTap: _novaQuestao,
                ),
              ),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: Buildactioncard(
                  icon: Icons.menu_book_outlined,
                  label: 'Novo material',
                  onTap: () => widget.onIrPara(Bottonnavbar.material),
                ),
              ),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                child: Buildactioncard(
                  icon: Icons.groups_outlined,
                  label: 'Ver turmas',
                  onTap: () => widget.onIrPara(Bottonnavbar.turmas),
                ),
              ),
            ],
          ),
          FutureBuilder<_DadosInicio>(
            future: _dados,
            builder: (context, snapshot) {
              if (snapshot.hasError) return _Erro(onTentar: _atualizar);
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return _conteudo(snapshot.data!);
            },
          ),
        ],
      ),
    );
  }

  Widget _conteudo(_DadosInicio dados) {
    final post = dados.post;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(titulo: 'Resumo da turma'),
        _ResumoCard(resumo: dados.resumo),
        SectionTitle(
          titulo: 'Mural',
          acao: 'Ver mural',
          onAcao: () => widget.onIrPara(Bottonnavbar.mural),
        ),
        if (post == null)
          const Text(
            'Nenhum aviso publicado.',
            style: TextStyle(color: Pallete.textSecondary),
          )
        else
          AppCard(
            onTap: () => widget.onIrPara(Bottonnavbar.mural),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.texto,
                  style:
                      const TextStyle(fontSize: 15, color: Pallete.textColor),
                ),
                const SizedBox(height: 8),
                Text(
                  formatarData(post.data),
                  style: const TextStyle(
                      fontSize: 13, color: Pallete.textSecondary),
                ),
              ],
            ),
          ),
        const SectionTitle(titulo: 'Atividades recentes'),
        if (dados.atividades.isEmpty)
          const Text(
            'Nenhuma atividade ainda.',
            style: TextStyle(color: Pallete.textSecondary),
          ),
        for (final atividade in dados.atividades)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _AtividadeTile(atividade: atividade),
          ),
      ],
    );
  }
}

/// Faixa verde com alunos, presença e nota média.
/// Tocar em "alunos" abre, ali mesmo, quantos são de cada polo.
class _ResumoCard extends StatefulWidget {
  final ResumoTurma resumo;

  const _ResumoCard({required this.resumo});

  @override
  State<_ResumoCard> createState() => _ResumoCardState();
}

class _ResumoCardState extends State<_ResumoCard> {
  bool _porPolo = false;

  @override
  Widget build(BuildContext context) {
    final resumo = widget.resumo;
    final temPolos = resumo.alunosPorPolo.isNotEmpty;
    const divisor = SizedBox(
      height: 30,
      child: VerticalDivider(color: Colors.white30, width: 1),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Pallete.greenColor,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkWell(
                onTap: temPolos
                    ? () => setState(() => _porPolo = !_porPolo)
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ResumoItem(
                    valor: '${resumo.alunos}',
                    legenda: 'alunos',
                    temSeta: temPolos,
                    expandido: _porPolo,
                  ),
                ),
              ),
              divisor,
              ResumoItem(
                valor: formatarPercentual(resumo.presenca),
                legenda: 'presença',
              ),
              divisor,
              ResumoItem(
                valor: formatarNota(resumo.notaMedia),
                legenda: 'nota média',
              ),
            ],
          ),
          // Abre e fecha com animação suave, sem trocar de tela.
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: !_porPolo
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Column(
                      children: [
                        const Divider(color: Colors.white30, height: 1),
                        const SizedBox(height: 8),
                        for (final MapEntry(key: polo, value: total)
                            in resumo.alunosPorPolo.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    color: Colors.white70, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    polo,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 15),
                                  ),
                                ),
                                Text(
                                  '$total ${total == 1 ? 'aluno' : 'alunos'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AtividadeTile extends StatelessWidget {
  final Atividade atividade;

  const _AtividadeTile({required this.atividade});

  IconData get _icone => switch (atividade.tipo) {
        TipoAtividade.questaoAprovada => Icons.check_circle,
        TipoAtividade.questaoCriada => Icons.description,
        TipoAtividade.materialPublicado => Icons.menu_book,
      };

  @override
  Widget build(BuildContext context) {
    return AppCard(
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

class _Erro extends StatelessWidget {
  final VoidCallback onTentar;

  const _Erro({required this.onTentar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          const Text(
            'Não foi possível carregar os dados.',
            style: TextStyle(color: Pallete.textSecondary),
          ),
          TextButton(onPressed: onTentar, child: const Text('Tentar de novo')),
        ],
      ),
    );
  }
}
