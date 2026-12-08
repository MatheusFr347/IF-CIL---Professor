import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/Professor/cadastro_professor.dart';
import 'package:app_ifacil/widgets/text_input.dart';
import 'package:app_ifacil/Professor/home.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/bg_button.dart';
import 'package:app_ifacil/widgets/button.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Estados que mudam a tela:
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false; // botão "Entrar com Email" mostra o spinner
  bool _mostrarTermos = false; // "Termos de uso" expande e recolhe o texto

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }


   Future<void> _entrarComEmail() async { //
    if (!_formKey.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      await AuthService().entrar(_email.text.trim(), _senha.text);
      if (!mounted) return;
      // pushReplacement: o botão "voltar" não retorna para o login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfessorHome()),
      );
    } catch (e) {
      if (!mounted) return;
      mostrarAviso(context, mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

   void _emBreve(String recurso) {
    if (_carregando) return; // ignora cliques durante o carregamento
    mostrarEmBreve(context, recurso);
  }

  void _alternarTermos() {
    setState(() {
      _mostrarTermos = !_mostrarTermos;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Rolável: evita overflow em telas pequenas.
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 100),
              Image.asset(
                'assets/images/logo_ifacil.png',
                width: 170,
                height: 170,
              ),
              const Text(
                'IFácil',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Pallete.greenColor,
                ),
              ),
              const SizedBox(height: 15),
              const SizedBox(
                width: 300,
                child: Center(
                  child: Text(
                    'Preparação inteligente para o IFMA',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, color: Pallete.blackColor),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SocialButton(
                iconName: 'google',
                label: 'Entrar com Google',
                onPressed: () => _emBreve('Login com Google'),
              ),
              const SizedBox(height: 12),
                Form(
                key: _formKey,
                child: SizedBox(
                  width: 300,
                  child: Column(
                    children: [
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
                        onSubmitted: (_) => _entrarComEmail(),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Mínimo de 6 caracteres'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Greenbutton(
                label: 'Entrar com Email',
                carregando: _carregando,
                onPressed: _entrarComEmail,
              ),
              const SizedBox(height: 12),
              BgButton(
                label: 'Criar conta',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CadastroProfessor()),
                ),
              ),
              const SizedBox(height: 80),
              const Text(
                'Ao continuar, você concorda com nossos',
                style: TextStyle(color: Pallete.blackColor),
              ),
              InkWell(
                onTap: _alternarTermos,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Termos de uso',
                      style: TextStyle(color: Pallete.greenColor),
                    ),
                    Icon(
                      _mostrarTermos ? Icons.expand_less : Icons.expand_more,
                      color: Pallete.greenColor,
                      size: 20,
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _mostrarTermos
                    ? const Padding(
                        padding: EdgeInsets.fromLTRB(32, 8, 32, 0),
                        child: Text(
                          // Texto de exemplo: substitua pelos termos reais.
                          'O IFácil é uma plataforma de estudos. Seus dados '
                          'são usados apenas para o funcionamento do app.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Pallete.blackColor,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}