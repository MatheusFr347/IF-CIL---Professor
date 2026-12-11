import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Mensagem de erro com o botão "Tentar de novo".
/// Usado no Início, no Perfil e em Atividades recentes.
class ErroCarregar extends StatelessWidget {
  final VoidCallback onTentar;
  final String mensagem;

  const ErroCarregar({
    super.key,
    required this.onTentar,
    this.mensagem = 'Não foi possível carregar os dados.',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mensagem,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Pallete.textSecondary),
          ),
          TextButton(onPressed: onTentar, child: const Text('Tentar de novo')),
        ],
      ),
    );
  }
}
