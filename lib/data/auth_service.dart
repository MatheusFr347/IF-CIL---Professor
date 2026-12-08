import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

/// Login, cadastro e saída do professor (Firebase Auth + Realtime Database).
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseDatabase.instance;

  User? get usuarioAtual => _auth.currentUser;

   /// Nome do usuário logado, lido de usuarios/<uid>/nome.
  Future<String?> nomeAtual() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final snap = await _db.ref('usuarios/$uid/nome').get();
    return snap.value as String?;
  }


  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: senha,
    );
    try {
      await _db.ref('usuarios/${cred.user!.uid}').set({
        'nome': nome,
        'email': email,
        'tipo': 'professor',
        'criadoEm': ServerValue.timestamp,
      });
    } catch (_) {
      // Se não conseguiu gravar o perfil, desfaz a conta para não ficar "órfã".
      await cred.user!.delete();
      rethrow;
    }
  }

  Future<void> entrar(String email, String senha) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: senha,
    );
    final tipo = await _db.ref('usuarios/${cred.user!.uid}/tipo').get();
    if (tipo.value != 'professor') {
      await _auth.signOut();
      throw Exception('Esta conta não é de professor.');
    }
  }

  Future<void> sair() => _auth.signOut();
}

/// Converte os erros do Firebase em mensagens para o usuário.
String mensagemDeErro(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha precisa ter pelo menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde.';
    }
    return 'Erro de autenticação (${e.code}).';
  }
  if (e is FirebaseException && e.code == 'permission-denied') {
    return 'Sem permissão no banco. Confira as regras.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}
