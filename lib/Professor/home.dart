import 'package:app_ifacil/Professor/dashboardinicial.dart';
import 'package:app_ifacil/Professor/modelProfessor/bottonNavBar.dart';
import 'package:app_ifacil/Professor/questoes.dart';
import 'package:app_ifacil/Professor/turmas.dart';
import 'package:app_ifacil/model/menu.dart';
import 'package:app_ifacil/widgets/em_breve.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Aba(),
      appBar: AppBar(
        leading: const MenuButton(),
        title: _aba == Bottonnavbar.inicio
            ? const _Logo()
            : Text(Bottonnavbar.abas[_aba].$2),
      ),
      body: IndexedStack(
        index: _aba,
        children: [
          DashboardInicial(onIrPara: _irPara),
          const Questoes(),
          const Turmas(),
          // Abas ainda não desenvolvidas (Material, Mural).
          for (final (icone, nome) in Bottonnavbar.abas.skip(3))
            EmBreve(titulo: nome, icone: icone),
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
