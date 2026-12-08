import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Campo de texto reutilizável do IFácil.
///
/// Uso:
/// ```dart
/// TextInputField(
///   label: 'Nome',
///   icone: Icons.person_outline,
///   textCapitalization: TextCapitalization.words,
///   validator: (valor) =>
///       (valor == null || valor.trim().isEmpty) ? 'Informe seu nome' : null,
///   onChanged: (texto) => setState(() => _nome = texto),
/// )
/// ```
class TextInputField extends StatefulWidget {
  /// Rótulo que flutua dentro do campo (estilo do login). Opcional.
  final String? label;

  /// Texto de exemplo dentro do campo (estilo formulário, com rótulo acima).
  final String? hint;
  final IconData? icone;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final bool enabled;
  final bool obscureText; //serve basicamente para esconder a senha

  /// 1 = linha única (padrão). Maior que 1 = texto longo (ex.: enunciado).
  final int maxLines;
  final int? minLines;

  const TextInputField({
    super.key,
    this.label,
    this.hint,
    this.icone,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction = TextInputAction.done,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.enabled = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
  });

  @override
  State<TextInputField> createState() => _TextInputFieldState();
}

class _TextInputFieldState extends State<TextInputField> {
  final _focusNode = FocusNode();

  // Usa o controller recebido; se não vier nenhum, cria um próprio.
  late final TextEditingController _controller;
  late final bool _controllerProprio;

  @override
  void initState() {
    super.initState();
    _controllerProprio = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    // Reconstrói o campo a cada letra para mostrar ou esconder o botão "limpar".
    _controller.addListener(_atualizar);
  }

  @override
  void dispose() {
    _controller.removeListener(_atualizar);
    if (_controllerProprio) _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _atualizar() => setState(() {});

  void _limpar() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      obscureText: widget.obscureText,
      focusNode: _focusNode,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: widget.icone == null ? null : Icon(widget.icone),
        // Só aparece quando há texto digitado.
        // Em campos de várias linhas o botão atrapalha; fica só no de 1 linha.
        suffixIcon: _controller.text.isEmpty ||
                !widget.enabled ||
                widget.maxLines != 1
            ? null
            : IconButton(
                tooltip: 'Limpar',
                icon: const Icon(Icons.close),
                onPressed: _limpar,
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Pallete.greenColor, width: 2),
        ),
      ),
    );
  }
}