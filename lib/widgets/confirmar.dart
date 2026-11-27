import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Pergunta "tem certeza?" e devolve true se a pessoa confirmou.
///
/// ```dart
/// if (await confirmar(context,
///     titulo: 'Excluir questão?', textoConfirmar: 'Excluir', perigoso: true)) {
///   ...
/// }
/// ```
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  String? mensagem,
  String textoConfirmar = 'Confirmar',
  bool perigoso = false, // botão vermelho para ações destrutivas
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: mensagem == null ? null : Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: Pallete.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            textoConfirmar,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: perigoso ? Pallete.dangerColor : Pallete.greenColor,
            ),
          ),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
