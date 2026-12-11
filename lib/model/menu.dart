import 'package:app_ifacil/Professor/perfil.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/avatar_inicial.dart';
import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => IconButton(
        icon: Image.asset('assets/images/iconmenu.png',
            width: 28, color: Colors.white),
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
    );
  }
}

/// Menu lateral: só o que não está na barra inferior (perfil, ajuda, sair).
class Aba extends StatelessWidget {
  /// Chamado ao tocar no cabeçalho ou em "Perfil".
  /// Quem cria o menu (ProfessorHome) decide o que fazer depois.
  final VoidCallback onAbrirPerfil;

  const Aba({super.key, required this.onAbrirPerfil});

  @override
  Widget build(BuildContext context) {
    // Fecha o menu e só depois abre o perfil.
    void abrirPerfil() {
      Navigator.pop(context);
      onAbrirPerfil();
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // O menu é recriado toda vez que abre, então o nome
            // sempre vem atualizado do banco.
            FutureBuilder<String?>(
              future: AuthService().nomeAtual(),
              builder: (context, snap) {
                final nome = snap.data ?? '';
                return ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: AvatarInicial(
                      nome: nome.isEmpty ? 'Professor' : nome, tamanho: 56),
                  title: Text(
                    nome.isEmpty ? 'Professor(a)' : nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Pallete.textColor,
                    ),
                  ),
                  subtitle: const Text('Ver perfil'),
                  onTap: abrirPerfil,
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 28),
              leading:
                  const Icon(Icons.person_outline, color: Pallete.textSecondary),
              title: const Text('Perfil', style: TextStyle(fontSize: 17)),
              onTap: abrirPerfil,
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 28),
              leading:
                  const Icon(Icons.help_outline, color: Pallete.textSecondary),
              title: const Text('Ajuda', style: TextStyle(fontSize: 17)),
              onTap: () {
                mostrarEmBreve(context, 'Ajuda');
                Navigator.pop(context);
              },
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 28),
              leading: const Icon(Icons.logout, color: Pallete.dangerColor),
              title: const Text(
                'Sair',
                style: TextStyle(fontSize: 17, color: Pallete.dangerColor),
              ),
              // Volta para a primeira tela (login).
              onTap: () => sairDaConta(context),
            ),
          ],
        ),
      ),
    );
  }
}
