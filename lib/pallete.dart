import 'package:flutter/material.dart';

/// Cores do IFácil. Use sempre daqui: não escreva cores direto nos widgets.
class Pallete {
  static const Color blackColor = Colors.black;
  static const Color greenColor = Color.fromRGBO(50, 160, 65, 1);
  static const Color backgroundColor = Colors.white;
  static const Color borderColor = Color.fromARGB(255, 197, 202, 199);

  // Tons inspirados no app de alimentação do IF.
  static const Color greenLight = Color(0xFFE6F4EA); // fundo de ícones e avatares
  static const Color cardColor = Color(0xFFF2F2F2); // fundo dos cards
  static const Color textColor = Color(0xFF212121); // títulos e textos principais
  static const Color textSecondary = Color(0xFF6B6B6B); // legendas e datas
  static const Color warningColor = Color(0xFFF29900); // nota/presença média
  static const Color dangerColor = Color(0xFFD93025); // nota/presença baixa
  static const Color chartColor = Color(0xFF7E57C2); // 2ª série dos gráficos
}

/// Medidas padrão de espaçamento e cantos arredondados.
class AppSizes {
  static const double padding = 16; // margem das telas e dos cards
  static const double gap = 12; // espaço entre itens lado a lado
  static const double radius = 12; // cantos dos cards
}
