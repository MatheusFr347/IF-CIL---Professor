import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/avatar_inicial.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/login_screen.dart';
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
  const Aba({super.key});

  static const _itens = [
    (Icons.person_outline, 'Perfil'),
    (Icons.help_outline, 'Ajuda'),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              contentPadding: EdgeInsets.all(20),
              leading: AvatarInicial(nome: 'Professor', tamanho: 56),
              title: Text(
                'Professor(a)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Pallete.textColor,
                ),
              ),
            ),
            const Divider(height: 1),
            for (final (icone, nome) in _itens)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 28),
                leading: Icon(icone, color: Pallete.textSecondary),
                title: Text(nome, style: const TextStyle(fontSize: 17)),
                onTap: () {
                  mostrarEmBreve(context, nome);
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
              onTap: () async {
                await AuthService().sair();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },

            ),
          ],
        ),
      ),
    );
  }
}
