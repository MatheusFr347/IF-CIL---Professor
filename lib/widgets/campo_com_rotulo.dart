import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Rótulo acima do campo, como no formulário do app de ticket.
///
/// ```dart
/// CampoComRotulo(
///   rotulo: 'Enunciado',
///   child: TextInputField(hint: 'Digite o enunciado...', maxLines: 5),
/// )
/// ```
class CampoComRotulo extends StatelessWidget {
  final String rotulo;
  final Widget child;
  final bool opcional;
  final String? ajuda; // texto pequeno abaixo do campo

  const CampoComRotulo({
    super.key,
    required this.rotulo,
    required this.child,
    this.opcional = false,
    this.ajuda,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: rotulo,
              children: [
                if (opcional)
                  const TextSpan(
                    text: ' (opcional)',
                    style: TextStyle(color: Pallete.textSecondary),
                  ),
              ],
            ),
            style: const TextStyle(fontSize: 15, color: Pallete.textColor),
          ),
          const SizedBox(height: 6),
          child,
          if (ajuda != null) ...[
            const SizedBox(height: 6),
            Text(
              ajuda!,
              style:
                  const TextStyle(fontSize: 13, color: Pallete.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
