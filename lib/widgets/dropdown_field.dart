import 'package:flutter/material.dart';

/// Lista de seleção genérica (o visual vem do tema, igual ao TextInputField).
///
/// ```dart
/// DropdownField<String>(
///   valor: _disciplina,
///   itens: Catalogo.disciplinas,
///   hint: 'Selecione',
///   onChanged: (v) => setState(() => _disciplina = v),
/// )
/// ```
/// Se [valor] puder mudar por fora (ex.: limpar ao trocar outro campo),
/// passe uma `key` que mude junto, para o campo ser recriado.
class DropdownField<T> extends StatelessWidget {
  final T? valor;
  final List<T> itens;
  final ValueChanged<T?> onChanged;
  final String hint;

  /// Como mostrar cada item. Padrão: `toString()`.
  final String Function(T item)? rotulo;

  /// Mensagem quando nada foi escolhido. null = campo não obrigatório.
  final String? mensagemObrigatorio;

  const DropdownField({
    super.key,
    required this.valor,
    required this.itens,
    required this.onChanged,
    this.hint = 'Selecione',
    this.rotulo,
    this.mensagemObrigatorio,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: valor,
      isExpanded: true,
      hint: Text(hint),
      onChanged: itens.isEmpty ? null : onChanged,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: mensagemObrigatorio == null
          ? null
          : (v) => v == null ? mensagemObrigatorio : null,
      items: [
        for (final item in itens)
          DropdownMenuItem<T>(
            value: item,
            child: Text(
              rotulo?.call(item) ?? item.toString(),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
