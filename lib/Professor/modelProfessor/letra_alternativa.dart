import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:flutter/material.dart';

/// Círculo com a letra da alternativa (A, B, C...). Verde quando é a correta.
/// Com [onTap] vira botão para marcar a resposta certa.
class LetraAlternativa extends StatelessWidget {
  final int indice;
  final bool correta;
  final VoidCallback? onTap;

  const LetraAlternativa({
    super.key,
    required this.indice,
    this.correta = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: correta,
      label: 'Alternativa ${letraAlternativa(indice)}',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: correta ? Pallete.greenColor : Pallete.backgroundColor,
            border: Border.all(
              color: correta ? Pallete.greenColor : Pallete.borderColor,
              width: 2,
            ),
          ),
          child: correta
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : Text(
                  letraAlternativa(indice),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Pallete.textSecondary,
                  ),
                ),
        ),
      ),
    );
  }
}
