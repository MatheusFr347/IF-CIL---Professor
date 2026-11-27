import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:flutter/material.dart';

/// "Baixar  [CSV] [PDF]". Sem ação definida, avisa "em breve".
class BotoesExportar extends StatelessWidget {
  final VoidCallback? onCsv;
  final VoidCallback? onPdf;

  const BotoesExportar({super.key, this.onCsv, this.onPdf});

  @override
  Widget build(BuildContext context) {
    Widget botao(String texto, VoidCallback? acao) => OutlinedButton(
          onPressed: acao ?? () => mostrarEmBreve(context, 'Exportar $texto'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Pallete.textColor,
            side: const BorderSide(color: Pallete.borderColor),
            shape: const StadiumBorder(),
            minimumSize: const Size(52, 34),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
          child: Text(texto),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Baixar',
          style: TextStyle(fontSize: 13, color: Pallete.textSecondary),
        ),
        const SizedBox(width: 8),
        botao('CSV', onCsv),
        const SizedBox(width: 6),
        botao('PDF', onPdf),
      ],
    );
  }
}
