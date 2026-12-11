import 'package:app_ifacil/pallete.dart';
import 'package:flutter/material.dart';

/// Funções auxiliares usadas em várias telas.

/// "Bom dia", "Boa tarde" ou "Boa noite" conforme a hora.
String saudacao([String? nome, DateTime? agora]) {
  final hora = (agora ?? DateTime.now()).hour;
  final who = (nome == null || nome.trim().isEmpty) ? 'professor(a)' : primeiroNome(nome);
  if (hora < 12) return 'Bom dia, $who';
  if (hora < 18) return 'Boa tarde, $who';
  return 'Boa noite, $who';
}

/// 24/09/2024
String formatarData(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';

/// 0.86 -> "86%"
String formatarPercentual(double valor) => '${(valor * 100).round()}%';

/// "agora", "há 5 min", "há 2 horas", "há 3 dias" ou a data.
String tempoRelativo(DateTime data, [DateTime? agora]) {
  final diferenca = (agora ?? DateTime.now()).difference(data);
  if (diferenca.inMinutes < 1) return 'agora';
  if (diferenca.inMinutes < 60) return 'há ${diferenca.inMinutes} min';
  if (diferenca.inHours < 24) {
    final h = diferenca.inHours;
    return 'há $h ${h == 1 ? 'hora' : 'horas'}';
  }
  if (diferenca.inDays < 7) {
    final d = diferenca.inDays;
    return 'há $d ${d == 1 ? 'dia' : 'dias'}';
  }
  return formatarData(data);
}

/// 7.75 -> "7.8"
String formatarNota(double nota) => nota.toStringAsFixed(1);

/// Média simples (0 se a lista estiver vazia).
double media(Iterable<double> valores) => valores.isEmpty
    ? 0
    : valores.reduce((a, b) => a + b) / valores.length;

/// Verde (≥ 7), laranja (≥ 5) ou vermelho para notas de 0 a 10.
Color corDaNota(double nota) => nota >= 7
    ? Pallete.greenColor
    : nota >= 5
        ? Pallete.warningColor
        : Pallete.dangerColor;

/// Verde (≥ 85%), laranja (≥ 75%) ou vermelho para presença de 0 a 1.
Color corDaPresenca(double presenca) => presenca >= 0.85
    ? Pallete.greenColor
    : presenca >= 0.75
        ? Pallete.warningColor
        : Pallete.dangerColor;

/// Junta só as partes preenchidas: ['Polo Centro', '', 'Manhã'] -> "Polo Centro · Manhã".
String juntar(Iterable<String> partes, [String separador = ' · ']) =>
    partes.where((p) => p.trim().isNotEmpty).join(separador);

/// "Ana Beatriz Costa" -> "Ana"
String primeiroNome(String nome) => nome.trim().split(' ').first;

/// Frase curta para a média do aluno (mesmos limites de [corDaNota]).
String classificarDesempenho(double nota) => nota >= 7
    ? 'Bom desempenho'
    : nota >= 5
        ? 'Desempenho regular'
        : 'Precisa de atenção';

/// 0 -> "A", 1 -> "B"...
String letraAlternativa(int indice) => String.fromCharCode(65 + indice);

/// Mensagem rápida no pé da tela (troca a anterior, se houver).
void mostrarAviso(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

/// Aviso rápido para recursos que ainda não têm tela.
void mostrarEmBreve(BuildContext context, String recurso) =>
    mostrarAviso(context, '$recurso: em breve');

String _doisDigitos(int n) => n.toString().padLeft(2, '0');
