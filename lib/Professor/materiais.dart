import 'package:app_ifacil/Professor/novo_material.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/data/catalogo.dart';
import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/material_estudo.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/confirmar.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Aba Material: materiais de estudo publicados pelos professores.
class Materiais extends StatefulWidget {
  const Materiais({super.key});

  @override
  State<Materiais> createState() => _MateriaisState();
}

class _MateriaisState extends State<Materiais> {
  // Criado uma vez: a lista se atualiza sozinha quando algo muda.
  late final Stream<List<MaterialEstudo>> _materiais = professorRepo.materiais();
  final String? _meuUid = AuthService().usuarioAtual?.uid;
  String? _filtro; // null = todas as disciplinas

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NovoMaterial.abrir(context),
        backgroundColor: Pallete.backgroundColor,
        foregroundColor: Pallete.greenColor,
        elevation: 6,
        shape: const StadiumBorder(
          side: BorderSide(color: Pallete.greenColor, width: 2),
        ),
        icon: const Icon(Icons.add_link),
        label: const Text(
          'Novo material',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<List<MaterialEstudo>>(
        stream: _materiais,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Não foi possível carregar os materiais.',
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

  Widget _lista(List<MaterialEstudo> todos) {
    final visiveis = _filtro == null
        ? todos
        : todos.where((m) => m.disciplina == _filtro).toList();

    return ListView(
      // Espaço no fim para o botão flutuante não cobrir o último card.
      padding: const EdgeInsets.fromLTRB(
          AppSizes.padding, AppSizes.padding, AppSizes.padding, 96),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('Todas', null),
            for (final d in Catalogo.disciplinas) _chip(d, d),
          ],
        ),
        const SizedBox(height: AppSizes.padding),
        if (visiveis.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Text(
              'Nenhum material publicado.\nToque em "Novo material" para começar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Pallete.textSecondary),
            ),
          ),
        for (final m in visiveis)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _card(m),
          ),
      ],
    );
  }

  Widget _chip(String rotulo, String? disciplina) {
    final selecionado = _filtro == disciplina;
    return ChoiceChip(
      label: Text(rotulo),
      selected: selecionado,
      labelStyle: TextStyle(
        color: selecionado ? Pallete.greenColor : Pallete.textColor,
        fontWeight: selecionado ? FontWeight.w600 : FontWeight.normal,
      ),
      onSelected: (_) => setState(() => _filtro = disciplina),
    );
  }

  IconData _icone(TipoMaterial tipo) => switch (tipo) {
        TipoMaterial.arquivo => Icons.description_outlined,
        TipoMaterial.video => Icons.play_circle_outline,
        TipoMaterial.link => Icons.link,
      };

  Widget _card(MaterialEstudo m) {
    final detalhes = [
      m.disciplina,
      m.tipo.rotulo,
      if (m.autorNome.isNotEmpty) m.autorNome,
      tempoRelativo(m.data),
    ].join(' · ');

    return AppCard(
      onTap: () => _abrir(m.url),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Pallete.greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icone(m.tipo), color: Pallete.greenColor),
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.titulo,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Pallete.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detalhes,
                  style: const TextStyle(
                      fontSize: 13, color: Pallete.textSecondary),
                ),
                if (m.descricao.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    m.descricao,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Pallete.textColor),
                  ),
                ],
                // Vídeo de apoio: abre com a mesma função do link principal.
                if (m.videoUrl.isNotEmpty)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Pallete.greenColor,
                    ),
                    onPressed: () => _abrir(m.videoUrl),
                    icon: const Icon(Icons.play_circle_outline, size: 18),
                    label: const Text('Vídeo de apoio'),
                  ),
              ],
            ),
          ),
          // Só o autor vê os botões de editar e excluir.
          if (m.autorId == _meuUid) ...[
            IconButton(
              tooltip: 'Editar material',
              icon: const Icon(Icons.edit_outlined,
                  color: Pallete.textSecondary),
              onPressed: () => NovoMaterial.abrir(context, material: m),
            ),
            IconButton(
              tooltip: 'Excluir material',
              icon: const Icon(Icons.delete_outline,
                  color: Pallete.dangerColor),
              onPressed: () => _excluir(m),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _abrir(String url) async {
    try {
      final abriu = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!abriu && mounted) {
        mostrarAviso(context, 'Não foi possível abrir o link.');
      }
    } catch (_) {
      if (mounted) mostrarAviso(context, 'Não foi possível abrir o link.');
    }
  }

  Future<void> _excluir(MaterialEstudo m) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir material?',
      mensagem: '"${m.titulo}" deixará de aparecer para os alunos. '
          'O arquivo no Google Drive não é apagado.',
      textoConfirmar: 'Excluir',
      perigoso: true,
    );
    if (!ok) return;
    try {
      await professorRepo.excluirMaterial(m.id);
    } catch (e) {
      if (mounted) mostrarAviso(context, mensagemDeErro(e));
    }
  }
}