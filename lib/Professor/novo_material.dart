import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/data/catalogo.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/material_estudo.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/campo_com_rotulo.dart';
import 'package:app_ifacil/widgets/dropdown_field.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:app_ifacil/widgets/text_input.dart';
import 'package:flutter/material.dart';

/// Formulário de material por link (mesmo padrão da NovaQuestao).
/// Sem [material]: publica um novo. Com [material]: edita.
class NovoMaterial extends StatefulWidget {
  final MaterialEstudo? material;

  const NovoMaterial({super.key, this.material});

  bool get editando => material != null;

  /// Abre o formulário. Devolve true se publicou ou salvou.
  static Future<bool> abrir(BuildContext context,
          {MaterialEstudo? material}) async =>
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => NovoMaterial(material: material)),
      ) ??
      false;

  @override
  State<NovoMaterial> createState() => _NovoMaterialState();
}

class _NovoMaterialState extends State<NovoMaterial> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  final _url = TextEditingController();
  final _videoUrl = TextEditingController();
  String? _disciplina;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    final m = widget.material;
    if (m == null) return;
    // Modo edição: preenche com os dados atuais (inclusive o vídeo).
    _titulo.text = m.titulo;
    _descricao.text = m.descricao;
    _url.text = m.url;
    _videoUrl.text = m.videoUrl;
    // Só seleciona a disciplina se ela existir no catálogo
    // (senão a lista de seleção não teria a opção e daria erro).
    if (Catalogo.disciplinas.contains(m.disciplina)) {
      _disciplina = m.disciplina;
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    _url.dispose();
    _videoUrl.dispose();
    super.dispose();
  }

  /// O vídeo é opcional: vazio passa; preenchido usa a mesma regra do link.
  String? _validarVideo(String? valor) =>
      (valor == null || valor.trim().isEmpty) ? null : _validarUrl(valor);

  /// Aceita só links completos que começam com https://
  String? _validarUrl(String? valor) {
    final uri = Uri.tryParse(valor?.trim() ?? '');
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Cole um link completo, começando com https://';
    }
    return null;
  }

  Future<void> _publicar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final m = widget.material;
      if (m == null) {
        await professorRepo.publicarMaterial(
          titulo: _titulo.text.trim(),
          disciplina: _disciplina!,
          descricao: _descricao.text.trim(),
          url: _url.text.trim(),
          videoUrl: _videoUrl.text.trim(),
        );
      } else {
        await professorRepo.atualizarMaterial(
          id: m.id,
          titulo: _titulo.text.trim(),
          disciplina: _disciplina!,
          descricao: _descricao.text.trim(),
          url: _url.text.trim(),
          videoUrl: _videoUrl.text.trim(), // vazio = remove o vídeo
        );
      }
      if (!mounted) return;
      mostrarAviso(context,
          widget.editando ? 'Alterações salvas.' : 'Material publicado.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) mostrarAviso(context, mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editando ? 'Editar material' : 'Novo material'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.padding),
          children: [
            CampoComRotulo(
              rotulo: 'Título',
              child: TextInputField(
                hint: 'Ex.: Lista de exercícios: frações',
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe o título'
                    : null,
              ),
            ),
            CampoComRotulo(
              rotulo: 'Disciplina',
              child: DropdownField<String>(
                valor: _disciplina,
                itens: Catalogo.disciplinas,
                mensagemObrigatorio: 'Escolha a disciplina',
                onChanged: (v) => setState(() => _disciplina = v),
              ),
            ),
            CampoComRotulo(
              rotulo: 'Link',
              ajuda: 'No Google Drive: Compartilhar → "Qualquer pessoa com o '
                  'link" → Leitor. Depois toque em "Copiar link".',
              child: TextInputField(
                hint: 'https://drive.google.com/...',
                icone: Icons.link,
                controller: _url,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                validator: _validarUrl,
              ),
            ),
            CampoComRotulo(
              rotulo: 'Link do vídeo de apoio (YouTube, Drive...)',
              opcional: true,
              ajuda: 'O aluno vê o botão "Assistir vídeo" junto do material.',
              child: TextInputField(
                hint: 'https://youtube.com/...',
                icone: Icons.play_circle_outline,
                controller: _videoUrl,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                validator: _validarVideo,
              ),
            ),
            CampoComRotulo(
              rotulo: 'Descrição',
              opcional: true,
              child: TextInputField(
                hint: 'O que o aluno vai encontrar neste material',
                controller: _descricao,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Greenbutton(
                label: widget.editando ? 'Salvar alterações' : 'Publicar material',
                textoCarregando: widget.editando ? 'Salvando...' : 'Publicando...',
                carregando: _enviando,
                onPressed: _publicar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
