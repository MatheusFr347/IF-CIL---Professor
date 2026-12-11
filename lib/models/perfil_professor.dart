import 'package:app_ifacil/models/conversores.dart';

/// Dados do professor logado, lidos de `usuarios/<uid>` no banco.
class PerfilProfessor {
  final String uid;
  final String nome;
  final String email;

  /// Data de criação da conta. Pode faltar em contas criadas pelo Console.
  final DateTime? criadoEm;

  const PerfilProfessor({
    required this.uid,
    required this.nome,
    required this.email,
    this.criadoEm,
  });

  factory PerfilProfessor.fromMap(String uid, Map<String, dynamic> map) =>
      PerfilProfessor(
        uid: uid,
        nome: map['nome'] as String? ?? '',
        email: map['email'] as String? ?? '',
        criadoEm: map['criadoEm'] == null ? null : lerData(map['criadoEm']),
      );
}
