import 'package:app_ifacil/Professor/dashboardinicial.dart';
import 'package:app_ifacil/Professor/modelProfessor/bottonNavBar.dart';
import 'package:app_ifacil/Professor/questoes.dart';
import 'package:app_ifacil/Professor/turmas.dart';
import 'package:app_ifacil/model/menu.dart';
import 'package:app_ifacil/widgets/em_breve.dart';
import 'package:app_ifacil/Professor/materiais.dart';
import 'package:app_ifacil/Professor/perfil.dart';
import 'package:flutter/material.dart';

/// Casca do professor: AppBar + menu lateral + barra inferior.
/// Cada aba é só o conteúdo; o IndexedStack mantém o estado (rolagem,
/// dados carregados) ao trocar de aba.
class ProfessorHome extends StatefulWidget {
  const ProfessorHome({super.key});

  @override
  State<ProfessorHome> createState() => _ProfessorHomeState();
}

class _ProfessorHomeState extends State<ProfessorHome> {
  int _aba = Bottonnavbar.inicio;

  void _irPara(int aba) => setState(() => _aba = aba);

  // Muda quando o nome é alterado no perfil: a chave nova recria o
  // Início, que busca o nome de novo para a saudação.
  int _versaoPerfil = 0;

  Future<void> _abrirPerfil() async {
    final nomeMudou = await Perfil.abrir(context);
    if (nomeMudou && mounted) setState(() => _versaoPerfil++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Aba(onAbrirPerfil: _abrirPerfil),
      appBar: AppBar(
        leading: const MenuButton(),
        title: _aba == Bottonnavbar.inicio
            ? const _Logo()
            : Text(Bottonnavbar.abas[_aba].$2),
      ),
      body: IndexedStack(
        index: _aba,
        children: [
          DashboardInicial(
            key: ValueKey(_versaoPerfil),
            onIrPara: _irPara,
          ),
          const Questoes(),
          const Turmas(),
          const Materiais(),
          // Mural ainda não foi desenvolvido.
          EmBreve(
            titulo: Bottonnavbar.abas[Bottonnavbar.mural].$2,
            icone: Bottonnavbar.abas[Bottonnavbar.mural].$1,
          ),
        ],
      ),
      bottomNavigationBar: Bottonnavbar(indiceAtual: _aba, onTap: _irPara),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/logo_ifacil.png', width: 32, height: 32),
        const SizedBox(width: 8),
        const Text('IFácil'),
      ],
    );
  }
}
