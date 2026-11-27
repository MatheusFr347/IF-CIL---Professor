import 'package:app_ifacil/Professor/modelProfessor/letra_alternativa.dart';
import 'package:app_ifacil/data/catalogo.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/campo_com_rotulo.dart';
import 'package:app_ifacil/widgets/dropdown_field.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:app_ifacil/widgets/rodape_fixo.dart';
import 'package:app_ifacil/widgets/section_title.dart';
import 'package:app_ifacil/widgets/text_input.dart';
import 'package:flutter/material.dart';

/// Formulário de questão (estilo da tela "Solicitar ticket").
/// Sem [questao]: cria uma nova. Com [questao]: edita (e volta para revisão).
class NovaQuestao extends StatefulWidget {
  final Questao? questao;

  const NovaQuestao({super.key, this.questao});

  bool get editando => questao != null;

  /// Abre o formulário. Devolve true se a questão foi enviada
  /// (e já mostra o aviso de sucesso).
  static Future<bool> abrir(BuildContext context, {Questao? questao}) async {
    final enviada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NovaQuestao(questao: questao)),
    );
    if (enviada == true && context.mounted) {
      final texto = questao == null
          ? 'Questão enviada para revisão'
          : 'Alterações salvas. A questão voltou para revisão';
      mostrarAviso(context, texto);
    }
    return enviada == true;
  }

  @override
  State<NovaQuestao> createState() => _NovaQuestaoState();
}

class _NovaQuestaoState extends State<NovaQuestao> {
  final _form = GlobalKey<FormState>();
  final _enunciado = TextEditingController();
  final _explicacao = TextEditingController();
  final _tag = TextEditingController();
  final _alternativas = List.generate(
    Catalogo.totalAlternativas,
    (_) => TextEditingController(),
  );

  String? _disciplina;
  String? _assunto;
  NivelQuestao _nivel = NivelQuestao.medio;
  final _tags = <String>[];
  int? _correta;
  bool _enviando = false;

  // Campos de texto obrigatórios: o rodapé escuta só eles, então digitar
  // redesenha apenas o botão e o aviso, não o formulário inteiro.
  late final _camposObrigatorios = Listenable.merge([
    _enunciado,
    ..._alternativas,
  ]);

  @override
  void initState() {
    super.initState();
    final q = widget.questao;
    if (q == null) return;
    // Modo edição: preenche com os dados atuais.
    // Disciplina/assunto só entram se existirem no catálogo
    // (senão a lista de seleção não teria a opção e daria erro).
    final assuntos = Catalogo.assuntosPorDisciplina[q.disciplina];
    if (assuntos != null) {
      _disciplina = q.disciplina;
      if (assuntos.contains(q.assunto)) _assunto = q.assunto;
    }
    _nivel = q.nivel;
    _tags.addAll(q.tags.take(Catalogo.maxTags));
    _enunciado.text = q.enunciado;
    _explicacao.text = q.explicacao;
    for (
      var i = 0;
      i < _alternativas.length && i < q.alternativas.length;
      i++
    ) {
      _alternativas[i].text = q.alternativas[i];
    }
    if (q.indiceCorreta < _alternativas.length) _correta = q.indiceCorreta;
  }

  @override
  void dispose() {
    _enunciado.dispose();
    _explicacao.dispose();
    _tag.dispose();
    for (final c in _alternativas) {
      c.dispose();
    }
    super.dispose();
  }

  String? _obrigatorio(String? texto) =>
      (texto == null || texto.trim().isEmpty) ? 'Campo obrigatório' : null;

  /// O que ainda falta para poder enviar (vazio = pode enviar).
  List<String> get _pendencias => [
    if (_disciplina == null) 'escolha a disciplina',
    if (_assunto == null) 'selecione um assunto',
    if (_enunciado.text.trim().isEmpty) 'preencha o enunciado',
    if (_alternativas.any((c) => c.text.trim().isEmpty))
      'preencha todas as alternativas',
    if (_correta == null) 'marque a alternativa correta',
  ];

  void _adicionarTag(String texto) {
    final tag = texto.trim();
    final repetida = _tags.any((t) => t.toLowerCase() == tag.toLowerCase());
    if (tag.isEmpty || repetida || _tags.length >= Catalogo.maxTags) return;
    setState(() => _tags.add(tag));
    _tag.clear();
  }

  Future<void> _enviar() async {
    final valido = _form.currentState!.validate();
    if (!valido || _pendencias.isNotEmpty) return;

    setState(() => _enviando = true);
    try {
      final questao = Questao(
        id: widget.questao?.id ?? '',
        criadaEm: widget.questao?.criadaEm,
        disciplina: _disciplina!,
        assunto: _assunto!,
        nivel: _nivel,
        tags: List.of(_tags),
        enunciado: _enunciado.text.trim(),
        alternativas: [for (final c in _alternativas) c.text.trim()],
        indiceCorreta: _correta!,
        explicacao: _explicacao.text.trim(),
      );
      if (widget.editando) {
        await professorRepo.atualizarQuestao(questao);
      } else {
        await professorRepo.enviarQuestao(questao);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarAviso(context, 'Não foi possível enviar. Tente de novo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editando ? 'Editar questão' : 'Nova questão'),
      ),
      body: Form(
        key: _form,
        // SingleChildScrollView (e não ListView) para todos os campos
        // existirem ao validar, mesmo os que estão fora da tela.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.padding,
            0,
            AppSizes.padding,
            AppSizes.padding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle(
                titulo: 'Classificação',
                subtitulo: 'Defina onde a questão será encontrada no banco.',
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CampoComRotulo(
                      rotulo: 'Disciplina',
                      child: DropdownField<String>(
                        valor: _disciplina,
                        itens: Catalogo.disciplinas,
                        mensagemObrigatorio: 'Obrigatório',
                        onChanged: (v) => setState(() {
                          _disciplina = v;
                          _assunto = null; // assuntos mudam com a disciplina
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.gap),
                  Expanded(
                    child: CampoComRotulo(
                      rotulo: 'Nível',
                      child: DropdownField<NivelQuestao>(
                        valor: _nivel,
                        itens: NivelQuestao.values,
                        rotulo: (n) => n.rotulo,
                        onChanged: (v) => setState(() => _nivel = v ?? _nivel),
                      ),
                    ),
                  ),
                ],
              ),
              CampoComRotulo(
                rotulo: 'Assunto da disciplina',
                child: DropdownField<String>(
                  // Recria o campo ao trocar a disciplina (limpa o assunto).
                  key: ValueKey(_disciplina),
                  valor: _assunto,
                  itens:
                      Catalogo.assuntosPorDisciplina[_disciplina] ?? const [],
                  hint: _disciplina == null
                      ? 'Escolha a disciplina primeiro'
                      : 'Selecione um assunto',
                  mensagemObrigatorio: 'Selecione um assunto',
                  onChanged: (v) => setState(() => _assunto = v),
                ),
              ),
              _campoTags(),
              const Divider(height: 32),
              const SectionTitle(
                titulo: 'Conteúdo',
                subtitulo: 'Escreva a pergunta e indique a resposta correta.',
              ),
              CampoComRotulo(
                rotulo: 'Enunciado',
                child: TextInputField(
                  controller: _enunciado,
                  hint: 'Digite o enunciado da questão...',
                  minLines: 4,
                  maxLines: 10,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  validator: _obrigatorio,
                ),
              ),
              _campoAlternativas(),
              const Divider(height: 32),
              const SectionTitle(
                titulo: 'Explicação (opcional)',
                subtitulo:
                    'Explique por que a alternativa marcada é a correta.',
              ),
              TextInputField(
                controller: _explicacao,
                hint: 'Apresente a resolução ou justificativa da resposta...',
                minLines: 4,
                maxLines: 10,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: RodapeFixo(
        // Escuta só os campos de texto: digitar redesenha apenas o botão.
        child: ListenableBuilder(
          listenable: _camposObrigatorios,
          builder: (context, _) => Greenbutton(
            label: widget.editando
                ? 'Salvar e reenviar para revisão'
                : 'Enviar para revisão',
            textoCarregando: 'Enviando...',
            carregando: _enviando,
            horizontalPadding: 16,
            // null = desativado (cinza) enquanto faltar algo.
            onPressed: _pendencias.isEmpty ? _enviar : null,
          ),
        ),
      ),
    );
  }

  Widget _campoTags() {
    final cheio = _tags.length >= Catalogo.maxTags;
    final sugestoes = (Catalogo.sugestoesTags[_disciplina] ?? const <String>[])
        .where((s) => !_tags.contains(s));

    return CampoComRotulo(
      rotulo: 'Tags',
      opcional: true,
      ajuda: 'Você pode adicionar até ${Catalogo.maxTags} tags.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextInputField(
                  controller: _tag,
                  hint: 'Digite uma tag',
                  enabled: !cheio,
                  onSubmitted: _adicionarTag,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: cheio ? null : () => _adicionarTag(_tag.text),
                child: const Text(
                  'Adicionar',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (_tags.isNotEmpty || (!cheio && sugestoes.isNotEmpty))
            const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Tags escolhidas (toque no x para remover).
              for (final tag in _tags)
                InputChip(
                  label: Text(tag),
                  selected: true,
                  onDeleted: () => setState(() => _tags.remove(tag)),
                ),
              // Sugestões da disciplina.
              if (!cheio)
                for (final s in sugestoes)
                  ActionChip(
                    label: Text('+ $s'),
                    onPressed: () => _adicionarTag(s),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campoAlternativas() {
    return CampoComRotulo(
      rotulo: 'Alternativas — marque a correta',
      ajuda: 'Toque na letra para marcar a resposta correta.',
      child: Column(
        children: [
          for (var i = 0; i < _alternativas.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: LetraAlternativa(
                      indice: i,
                      correta: _correta == i,
                      onTap: () => setState(() => _correta = i),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextInputField(
                      controller: _alternativas[i],
                      hint: 'Alternativa ${letraAlternativa(i)}',
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: i == _alternativas.length - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      validator: _obrigatorio,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
