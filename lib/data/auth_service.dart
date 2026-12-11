import 'package:app_ifacil/models/perfil_professor.dart';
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

  /// Perfil completo do usuário logado (nome, e-mail, data de criação).
  Future<PerfilProfessor> perfilAtual() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Nenhum usuário logado.');
    final snap = await _db.ref('usuarios/${user.uid}').get();
    final dados = snap.value is Map
        ? Map<String, dynamic>.from(snap.value as Map)
        : <String, dynamic>{};
    // Se o e-mail não estiver salvo no banco, usa o do Firebase Auth.
    dados['email'] ??= user.email ?? '';
    return PerfilProfessor.fromMap(user.uid, dados);
  }

  /// Troca o nome exibido (grava só o campo `nome`, o resto fica igual).
  Future<void> atualizarNome(String nome) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Nenhum usuário logado.');
    await _db.ref('usuarios/$uid').update({'nome': nome});
  }

  /// Troca a senha. O Firebase exige login recente para isso, então
  /// primeiro confirmamos a senha atual (reautenticação).
  Future<void> alterarSenha({
    required String senhaAtual,
    required String novaSenha,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Nenhum usuário logado.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: senhaAtual),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw Exception('Senha atual incorreta.');
      }
      rethrow;
    }
    await user.updatePassword(novaSenha);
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
      case 'requires-recent-login':
        return 'Por segurança, saia e entre de novo antes de trocar a senha.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde.';
    }
    return 'Erro de autenticação (${e.code}).';
  }
  if (e is FirebaseException && e.code == 'unauthorized') {
    return 'Sem permissão para enviar o arquivo. Confira as regras do Storage.';
  }
  if (e is FirebaseException && e.code == 'permission-denied') {
    return 'Sem permissão no banco. Confira as regras.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}
