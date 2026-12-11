import 'package:app_ifacil/data/repositorios.dart';
import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/widgets/atividade_tile.dart';
import 'package:app_ifacil/widgets/erro_carregar.dart';
import 'package:flutter/material.dart';

/// Lista completa das atividades recentes do professor
/// (o Início mostra só as 5 últimas).
class Atividades extends StatefulWidget {
  const Atividades({super.key});

  /// Quantas atividades mostrar nesta tela.
  static const limite = 50;

  static Future<void> abrir(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Atividades()),
      );

  @override
  State<Atividades> createState() => _AtividadesState();
}

class _AtividadesState extends State<Atividades> {
  late Future<List<Atividade>> _atividades = _carregar();

  Future<List<Atividade>> _carregar() =>
      professorRepo.atividadesRecentes(limite: Atividades.limite);

  // Puxar para baixo atualiza (mesmo padrão do Início).
  Future<void> _atualizar() async {
    final nova = _carregar();
    setState(() => _atividades = nova);
    await nova;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atividades recentes')),
      body: RefreshIndicator(
        onRefresh: _atualizar,
        child: FutureBuilder<List<Atividade>>(
          future: _atividades,
          builder: (context, snap) {
            if (snap.hasError) {
              return ListView(children: [ErroCarregar(onTentar: _atualizar)]);
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final lista = snap.data!;
            if (lista.isEmpty) {
              // ListView para o "puxar para atualizar" funcionar mesmo vazio.
              return ListView(
                padding: const EdgeInsets.all(32),
                children: const [
                  Text(
                    'Nenhuma atividade ainda.\n'
                    'Crie uma questão ou publique um material para começar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Pallete.textSecondary),
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.padding),
              itemCount: lista.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => AtividadeTile(atividade: lista[i]),
            );
          },
        ),
      ),
    );
  }
}
