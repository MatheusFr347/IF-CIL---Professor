import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/login_screen.dart';
import 'package:app_ifacil/models/perfil_professor.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:app_ifacil/widgets/avatar_inicial.dart';
import 'package:app_ifacil/widgets/campo_com_rotulo.dart';
import 'package:app_ifacil/widgets/confirmar.dart';
import 'package:app_ifacil/widgets/erro_carregar.dart';
import 'package:app_ifacil/widgets/greenbutton.dart';
import 'package:app_ifacil/widgets/text_input.dart';
import 'package:flutter/material.dart';

/// Sai da conta e volta para o login, limpando a pilha de telas.
/// Usado pelo menu lateral e pela tela de perfil.
Future<void> sairDaConta(BuildContext context) async {
  await AuthService().sair();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

/// Tela "Meu perfil": mostra os dados do professor logado e permite
/// trocar o nome, trocar a senha e sair.
class Perfil extends StatefulWidget {
  const Perfil({super.key});

  /// Abre o perfil. Devolve true se o nome foi alterado
  /// (quem abriu pode recarregar o nome exibido).
  static Future<bool> abrir(BuildContext context) async =>
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const Perfil()),
      ) ??
      false;

  @override
  State<Perfil> createState() => _PerfilState();
}

class _PerfilState extends State<Perfil> {
  final _auth = AuthService();
  late Future<PerfilProfessor> _perfil = _auth.perfilAtual();
  bool _nomeAlterado = false;

  void _recarregar() => setState(() => _perfil = _auth.perfilAtual());

  Future<void> _editarNome(String nomeAtual) async {
    final novo = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoNome(nomeAtual: nomeAtual),
    );
    if (novo == null || novo == nomeAtual || !mounted) return;
    try {
      await _auth.atualizarNome(novo);
      if (!mounted) return;
      _nomeAlterado = true;
      mostrarAviso(context, 'Nome atualizado.');
      _recarregar();
    } catch (e) {
      if (mounted) mostrarAviso(context, mensagemDeErro(e));
    }
  }

  Future<void> _sair() async {
    if (await confirmar(context,
        titulo: 'Sair da conta?', textoConfirmar: 'Sair', perigoso: true)) {
      if (mounted) await sairDaConta(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // PopScope devolve _nomeAlterado para quem abriu a tela,
    // mesmo quando o usuário volta pela seta do AppBar ou do celular.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _nomeAlterado);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Meu perfil')),
        body: FutureBuilder<PerfilProfessor>(
          future: _perfil,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErroCarregar(
                mensagem: mensagemDeErro(snap.error!),
                onTentar: _recarregar,
              );
            }
            final perfil = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(AppSizes.padding),
              children: [
                _Cabecalho(perfil: perfil),
                const SizedBox(height: AppSizes.padding),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Item(
                        icone: Icons.badge_outlined,
                        titulo: 'Nome',
                        valor: perfil.nome.isEmpty ? '—' : perfil.nome,
                        onTap: () => _editarNome(perfil.nome),
                      ),
                      const Divider(height: 1),
                      _Item(
                        icone: Icons.email_outlined,
                        titulo: 'E-mail',
                        valor: perfil.email,
                      ),
                      if (perfil.criadoEm != null) ...[
                        const Divider(height: 1),
                        _Item(
                          icone: Icons.calendar_today_outlined,
                          titulo: 'Conta criada em',
                          valor: formatarData(perfil.criadoEm!),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.padding),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Item(
                        icone: Icons.lock_outline,
                        titulo: 'Alterar senha',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const _AlterarSenha()),
                        ),
                      ),
                      const Divider(height: 1),
                      _Item(
                        icone: Icons.logout,
                        titulo: 'Sair',
                        cor: Pallete.dangerColor,
                        onTap: _sair,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Avatar grande + nome + "Professor(a)".
class _Cabecalho extends StatelessWidget {
  final PerfilProfessor perfil;

  const _Cabecalho({required this.perfil});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        AvatarInicial(nome: perfil.nome, tamanho: 88, preenchido: true),
        const SizedBox(height: AppSizes.gap),
        Text(
          perfil.nome.isEmpty ? 'Professor(a)' : perfil.nome,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Pallete.textColor,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Professor(a)',
          style: TextStyle(color: Pallete.textSecondary),
        ),
      ],
    );
  }
}

/// Linha do card: ícone, título, valor (opcional) e seta se for clicável.
class _Item extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? valor;
  final VoidCallback? onTap;
  final Color cor;

  const _Item({
    required this.icone,
    required this.titulo,
    this.valor,
    this.onTap,
    this.cor = Pallete.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icone, color: cor == Pallete.textColor ? Pallete.greenColor : cor),
      title: Text(
        titulo,
        style: TextStyle(
          color: valor == null ? cor : Pallete.textSecondary,
          fontSize: valor == null ? 16 : 13,
        ),
      ),
      subtitle: valor == null
          ? null
          : Text(valor!,
              style: const TextStyle(fontSize: 16, color: Pallete.textColor)),
      trailing: onTap == null
          ? null
          : Icon(valor == null ? Icons.chevron_right : Icons.edit_outlined,
              color: Pallete.textSecondary),
      onTap: onTap,
    );
  }
}

/// Caixinha para digitar o novo nome. Devolve o nome digitado ou null.
class _DialogoNome extends StatefulWidget {
  final String nomeAtual;

  const _DialogoNome({required this.nomeAtual});

  @override
  State<_DialogoNome> createState() => _DialogoNomeState();
}

class _DialogoNomeState extends State<_DialogoNome> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.nomeAtual);

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _nome.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alterar nome'),
      content: Form(
        key: _formKey,
        child: TextInputField(
          hint: 'Seu nome completo',
          controller: _nome,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) => _salvar(),
          validator: (v) => (v == null || v.trim().length < 3)
              ? 'Informe seu nome'
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar',
              style: TextStyle(color: Pallete.textSecondary)),
        ),
        TextButton(
          onPressed: _salvar,
          child: const Text('Salvar',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Pallete.greenColor)),
        ),
      ],
    );
  }
}

/// Formulário de troca de senha: senha atual + nova senha + confirmação.
class _AlterarSenha extends StatefulWidget {
  const _AlterarSenha();

  @override
  State<_AlterarSenha> createState() => _AlterarSenhaState();
}

class _AlterarSenhaState extends State<_AlterarSenha> {
  final _formKey = GlobalKey<FormState>();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _salvando = false;

  @override
  void dispose() {
    _atual.dispose();
    _nova.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await AuthService().alterarSenha(
        senhaAtual: _atual.text,
        novaSenha: _nova.text,
      );
      if (!mounted) return;
      mostrarAviso(context, 'Senha alterada.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) mostrarAviso(context, mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alterar senha')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.padding),
          children: [
            CampoComRotulo(
              rotulo: 'Senha atual',
              child: TextInputField(
                hint: 'Digite sua senha atual',
                icone: Icons.lock_outline,
                controller: _atual,
                obscureText: true,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Informe a senha atual' : null,
              ),
            ),
            CampoComRotulo(
              rotulo: 'Nova senha',
              ajuda: 'Pelo menos 6 caracteres.',
              child: TextInputField(
                hint: 'Digite a nova senha',
                icone: Icons.lock_reset,
                controller: _nova,
                obscureText: true,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.length < 6) {
                    return 'A senha precisa ter pelo menos 6 caracteres';
                  }
                  if (v == _atual.text) {
                    return 'A nova senha deve ser diferente da atual';
                  }
                  return null;
                },
              ),
            ),
            CampoComRotulo(
              rotulo: 'Confirmar nova senha',
              child: TextInputField(
                hint: 'Repita a nova senha',
                icone: Icons.lock_reset,
                controller: _confirmacao,
                obscureText: true,
                onSubmitted: (_) => _salvar(),
                validator: (v) =>
                    v != _nova.text ? 'As senhas não conferem' : null,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Greenbutton(
                label: 'Salvar nova senha',
                textoCarregando: 'Salvando...',
                carregando: _salvando,
                onPressed: _salvar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
