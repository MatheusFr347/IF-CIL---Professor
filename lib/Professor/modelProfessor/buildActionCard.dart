import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Atalho do Início (Nova questão, Novo material, Ver turmas).
class Buildactioncard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const Buildactioncard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Pallete.greenColor, size: 26),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Pallete.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
