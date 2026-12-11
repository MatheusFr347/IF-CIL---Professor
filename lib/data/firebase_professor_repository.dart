import 'package:app_ifacil/data/mock_professor_repository.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:app_ifacil/data/auth_service.dart';
import 'package:app_ifacil/models/material_estudo.dart';
import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/models/resumo_turma.dart';
import 'package:app_ifacil/models/turma.dart';

/// Questões, materiais, atividades e alunos no Realtime Database;
/// o resto (mural…) continua no Mock.
class FirebaseProfessorRepository extends MockProfessorRepository {
  final _ref = FirebaseDatabase.instance.ref('questoes');
  final _materiais = FirebaseDatabase.instance.ref('materiais');
  final _usuarios = FirebaseDatabase.instance.ref('usuarios'); //referencia para o nó materiais do banco de dados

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

 // ---- Materiais ----

  @override
  Stream<List<MaterialEstudo>> materiais() =>
      _materiais.orderByChild('data').onValue.map((evento) => evento
          .snapshot.children
          .map((f) => MaterialEstudo.fromMap(
                f.key!,
                Map<String, dynamic>.from(f.value as Map),
              ))
          .toList()
          .reversed // o banco entrega do mais antigo ao mais novo
          .toList());

  /// Campos que o professor preenche no formulário. Usado ao publicar e ao
  /// editar, para os dois gravarem exatamente o mesmo formato.
  /// `tipo` vem do link principal: YouTube vira "video" (o app do aluno
  /// mostra "Assistir vídeo"); Drive/PDF vira "arquivo".
  Map<String, Object?> _camposMaterial({
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    required String videoUrl,
  }) =>
      {
        'titulo': titulo,
        'disciplina': disciplina,
        'descricao': descricao,
        'url': url,
        'tipo': TipoMaterial.detectar(url).name,
        // null no update() apaga o campo do banco.
        'videoUrl': videoUrl.isEmpty ? null : videoUrl,
      };

  @override
  Future<void> publicarMaterial({
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  }) async {
    await _materiais.push().set({
      ..._camposMaterial(
        titulo: titulo,
        disciplina: disciplina,
        descricao: descricao,
        url: url,
        videoUrl: videoUrl,
      )..removeWhere((_, valor) => valor == null), // sem vídeo: nem manda o campo
      'autorId': _uid,
      'autorNome': await AuthService().nomeAtual() ?? '',
      'data': ServerValue.timestamp,
    });
  }

  /// update() troca só esses campos: autorId, autorNome e data continuam.
  @override
  Future<void> atualizarMaterial({
    required String id,
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  }) =>
      _materiais.child(id).update(_camposMaterial(
            titulo: titulo,
            disciplina: disciplina,
            descricao: descricao,
            url: url,
            videoUrl: videoUrl,
          ));

  @override
  Future<void> excluirMaterial(String id) => _materiais.child(id).remove();

  // ---- Atividades recentes ----

  /// Não existe um nó "atividades" no banco: as atividades são montadas a
  /// partir do que o professor já fez, reaproveitando [minhasQuestoes] e
  /// [materiais]. Assim não é preciso gravar nada a mais nem mudar as regras.
  @override
  Future<List<Atividade>> atividadesRecentes({int limite = 5}) async {
    // `.first` pega o valor atual de cada Stream; as duas buscas rodam juntas.
    final (questoes, todosMateriais) =
        await (minhasQuestoes().first, materiais().first).wait;

    final atividades = [
      for (final q in questoes)
        Atividade(
          id: 'questao_${q.id}',
          descricao: 'Você enviou uma questão de ${q.disciplina}'
              '${q.assunto.isEmpty ? '' : ' (${q.assunto})'}'
              ' · ${q.status.rotulo}',
          tipo: q.status == StatusQuestao.aprovada
              ? TipoAtividade.questaoAprovada
              : TipoAtividade.questaoCriada,
          data: q.criadaEm,
        ),
      // materiais() traz os de todos os professores: fica só com os meus.
      for (final m in todosMateriais.where((m) => m.autorId == _uid))
        Atividade(
          id: 'material_${m.id}',
          descricao: 'Você publicou o material "${m.titulo}"',
          tipo: TipoAtividade.materialPublicado,
          data: m.data,
        ),
    ]..sort((a, b) => b.data.compareTo(a.data)); // mais recentes primeiro

    return atividades.take(limite).toList();
  }

  // ---- Turmas ----
  //
  // Os alunos são os cadastrados pelo app do aluno em `usuarios/<uid>`
  // (tipo "aluno"). Presença, notas, faltas e simulados ainda não são
  // contabilizados, então ficam zerados: o Aluno.fromMap já usa 0 quando
  // o campo não existe no banco.

  /// Alunos do banco, em ordem alfabética.
  @override
  Future<List<Aluno>> alunos() async {
    final snap = await _usuarios.orderByChild('tipo').equalTo('aluno').get();
    return [
      for (final filho in snap.children)
        _alunoDoBanco(filho.key!, Map<String, dynamic>.from(filho.value as Map)),
    ]..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
  }

  /// Converte o cadastro do app do aluno para o model [Aluno].
  /// O app do aluno grava só `polo` (o nome); ele serve também de id.
  Aluno _alunoDoBanco(String uid, Map<String, dynamic> dados) {
    final email = dados['email'] as String? ?? '';
    final nome = (dados['nome'] as String? ?? '').trim();
    final polo = (dados['polo'] as String? ?? '').trim();
    // Passa só os campos que conhecemos. O app do aluno grava outros campos
    // com formatos diferentes (ex.: `ultimoSimulado` é um objeto, não uma
    // data) e repassá-los ao Aluno.fromMap quebrava a conversão.
    return Aluno.fromMap(uid, {
      'email': email,
      // Sem nome cadastrado: usa o começo do e-mail para não ficar em branco.
      'nome': nome.isNotEmpty ? nome : email.split('@').first,
      'poloId': polo.isEmpty ? _semPolo : polo,
      'poloNome': polo.isEmpty ? _semPolo : polo,
    });
  }

  static const _semPolo = 'Sem polo';

  /// Os polos não têm nó próprio no banco: são os nomes de polo
  /// que aparecem nos alunos (sem repetir), reaproveitando [alunos].
  @override
  Future<List<Polo>> polos() async {
    final nomes = {for (final a in await alunos()) a.poloNome}.toList()..sort();
    return [
      for (final nome in nomes)
        Polo(id: nome, nome: nome, dias: '', horario: '', turno: ''),
    ];
  }

  /// Resumo do Início com os alunos reais (presença e nota ainda zeradas).
  @override
  Future<ResumoTurma> resumoTurma() async {
    final lista = await alunos();
    final porPolo = <String, int>{};
    for (final a in lista) {
      porPolo[a.poloNome] = (porPolo[a.poloNome] ?? 0) + 1;
    }
    return ResumoTurma(
      alunos: lista.length,
      presenca: 0,
      notaMedia: 0,
      alunosPorPolo: porPolo,
    );
  }

  /// Ainda não há histórico mensal: os gráficos de evolução ficam vazios.
  @override
  Future<List<DesempenhoMensal>> evolucao() async => const [];

  /// Ainda não há eventos registrados: mostra "Nenhuma atividade registrada".
  @override
  Future<List<EventoAluno>> historicoDoAluno(String alunoId) async => const [];
}
