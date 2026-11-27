import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Quadrado verde-claro com a inicial do nome (menu lateral, lista de alunos).
class AvatarInicial extends StatelessWidget {
  final String nome;
  final double tamanho;

  /// true = fundo verde e letra branca (destaque, ex.: cabeçalho do aluno).
  final bool preenchido;

  const AvatarInicial({
    super.key,
    required this.nome,
    this.tamanho = 48,
    this.preenchido = false,
  });

  @override
  Widget build(BuildContext context) {
    final texto = nome.trim();
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: preenchido ? Pallete.greenColor : Pallete.greenLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto.isEmpty ? '?' : texto[0].toUpperCase(),
        style: TextStyle(
          color: preenchido ? Colors.white : Pallete.greenColor,
          fontSize: tamanho * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
