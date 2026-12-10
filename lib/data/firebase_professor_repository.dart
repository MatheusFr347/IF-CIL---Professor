import 'package:app_ifacil/data/mock_professor_repository.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

/// Questões no Realtime Database; o resto (turmas, mural…) continua no Mock.
class FirebaseProfessorRepository extends MockProfessorRepository {
  final _ref = FirebaseDatabase.instance.ref('questoes');

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Map<String, dynamic> _paraBanco(Questao q) => {
        ...q.toMap(),
        'criadaEm': q.criadaEm.millisecondsSinceEpoch, // RTDB não aceita DateTime
        'autorId': _uid,
      };

  @override
  Stream<List<Questao>> minhasQuestoes() =>
      _ref.orderByChild('autorId').equalTo(_uid).onValue.map((evento) {
        final lista = evento.snapshot.children
            .map((filho) => Questao.fromMap(
                  filho.key!,
                  Map<String, dynamic>.from(filho.value as Map),
                ))
            .toList()
          ..sort((a, b) => b.criadaEm.compareTo(a.criadaEm));
        return lista;
      });

  @override
  Future<Questao> enviarQuestao(Questao questao) async {
    final novo = _ref.push();
    final q = questao.copyWith(id: novo.key, status: StatusQuestao.emRevisao);
    await novo.set(_paraBanco(q));
    return q;
  }

  @override
  Future<Questao> atualizarQuestao(Questao questao) async {
    final q = questao.copyWith(status: StatusQuestao.emRevisao, motivoRecusa: '');
    await _ref.child(q.id).set(_paraBanco(q)); 
    return q;
  }

  @override
  Future<void> reenviarQuestao(String id) => _ref.child(id).update({
        'status': StatusQuestao.emRevisao.name,
        'motivoRecusa': '',
      });

  @override
  Future<void> excluirQuestao(String id) => _ref.child(id).remove();

  @override
  Future<void> solicitarExclusao(String id) =>
      _ref.child(id).update({'exclusaoSolicitada': true});
}
