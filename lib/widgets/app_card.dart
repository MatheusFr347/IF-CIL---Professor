import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Card base do IFácil (cinza, cantos arredondados, sem sombra),
/// no estilo do app de alimentação do IF.
///
/// Use como fundo de qualquer item: aviso do mural, atividade, polo, aluno...
/// Com [onTap] ele mostra o efeito de toque.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSizes.padding),
    this.color = Pallete.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppSizes.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
