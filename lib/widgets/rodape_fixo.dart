import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Faixa fixa no pé da tela com o botão principal (ex.: "Enviar solicitação"
/// do app de ticket). Use em `Scaffold(bottomNavigationBar: RodapeFixo(...))`.
class RodapeFixo extends StatelessWidget {
  final Widget child;

  const RodapeFixo({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Pallete.backgroundColor,
        border: Border(top: BorderSide(color: Pallete.borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
