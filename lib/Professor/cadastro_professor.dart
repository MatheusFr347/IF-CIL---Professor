
import 'package:app_ifacil/Professor/home.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:app_ifacil/widgets/text_input.dart';
import 'package:flutter/material.dart';

class CadastroProfessor extends StatefulWidget {
  const CadastroProfessor({super.key});

  @override
  State<CadastroProfessor> createState() => _CadastroProfessorState();
}

class _CadastroProfessorState extends State<CadastroProfessor> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      await AuthService().cadastrar(
        nome: _nome.text.trim(),
        email: _email.text.trim(),
        senha: _senha.text,
      );
      if (!mounted) return;
      // Já entra logado e limpa a pilha de telas (login + cadastro).
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ProfessorHome()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      mostrarAviso(context, mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextInputField(
                label: 'Nome completo',
                icone: Icons.person_outline,
                controller: _nome,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe seu nome'
                    : null,
              ),
              const SizedBox(height: 12),
              TextInputField(
                label: 'E-mail',
                icone: Icons.email_outlined,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Informe um e-mail válido'
                    : null,
              ),
              const SizedBox(height: 12),
              TextInputField(
                label: 'Senha',
                icone: Icons.lock_outline,
                controller: _senha,
                obscureText: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Mínimo de 6 caracteres'
                    : null,
              ),
              const SizedBox(height: 24),
              Greenbutton(
                label: 'Criar conta',
                textoCarregando: 'Criando...',
                carregando: _carregando,
                onPressed: _cadastrar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}