import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Barra inferior do professor. Quem guarda a aba atual é a ProfessorHome;
/// aqui só desenhamos e avisamos o toque.
class Bottonnavbar extends StatelessWidget {
  final int indiceAtual;
  final ValueChanged<int> onTap;

  const Bottonnavbar({
    super.key,
    required this.indiceAtual,
    required this.onTap,
  });

  // Índices das abas: use estes nomes em vez de números soltos.
  static const inicio = 0;
  static const questoes = 1;
  static const turmas = 2;
  static const material = 3;
  static const mural = 4;

  /// Lista única das abas (ícone, nome), usada também pelo título da AppBar.
  static const abas = [
    (Icons.home_outlined, 'Início'),
    (Icons.description_outlined, 'Questões'),
    (Icons.groups_outlined, 'Turmas'),
    (Icons.menu_book_outlined, 'Material'),
    (Icons.chat_bubble_outline, 'Mural'),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Pallete.greenColor,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      currentIndex: indiceAtual,
      onTap: onTap,
      items: [
        for (final (icone, nome) in abas)
          BottomNavigationBarItem(icon: Icon(icone), label: nome),
      ],
    );
  }
}
