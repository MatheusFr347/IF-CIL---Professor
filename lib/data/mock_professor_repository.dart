import 'dart:async';
import 'package:app_ifacil/data/professor_repository.dart';
import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/models/post_mural.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:app_ifacil/models/resumo_turma.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/models/material_estudo.dart';

/// Dados fictícios no mesmo formato de documentos do Firestore
/// (map + id), para a troca pelo Firebase ser direta.
/// Tudo fica só na memória: fechou o app, volta ao inicial.
class MockProfessorRepository implements ProfessorRepository {
  // Simula o tempo de resposta da rede.
  static const _atraso = Duration(milliseconds: 400);

  late final List<Atividade> _atividades = _atividadesIniciais();
  late final List<Questao> _questoes = _questoesIniciais();
  final _questoesAlteradas = StreamController<List<Questao>>.broadcast();
  int _proximoId = 100;

  // ---- Início ----

  @override
  Future<ResumoTurma> resumoTurma() async {
    await Future.delayed(_atraso);
    // Calculado dos alunos fictícios, para bater com a aba Turmas.
    double mediaDe(Iterable<double> v) => v.reduce((a, b) => a + b) / v.length;
    return ResumoTurma.fromMap({
      'alunos': _alunos.length,
      'presenca': mediaDe(_alunos.map((a) => a.presenca)),
      'notaMedia': mediaDe(_alunos.map((a) => a.notaMedia)),
      'alunosPorPolo': {
        for (final polo in _polos)
          polo.nome: _alunos.where((a) => a.poloId == polo.id).length,
      },
    });
  }

  @override
  Future<PostMural?> ultimoPost() async {
    await Future.delayed(_atraso);
    return PostMural.fromMap('post1', {
      'texto': 'Prova na próxima semana. Estudem os capítulos 3 e 4.',
      'data': '2024-09-24T10:00:00',
    });
  }

  @override
  Future<List<Atividade>> atividadesRecentes({int limite = 5}) async {
    await Future.delayed(_atraso);
    return _atividades.take(limite).toList();
  }

  // ---- Questões ----

  @override
  Stream<List<Questao>> minhasQuestoes() async* {
    await Future.delayed(_atraso);
    yield List.unmodifiable(_questoes); // estado atual
    yield* _questoesAlteradas.stream; // e cada mudança depois
  }

  @override
  Future<Questao> enviarQuestao(Questao questao) async {
    await Future.delayed(_atraso);
    final salva = questao.copyWith(
      id: 'q${_proximoId++}',
      status: StatusQuestao.emRevisao,
    );
    _questoes.insert(0, salva);
    _registrar("Você enviou '${_nome(salva)}' para revisão");
    return salva;
  }

  @override
  Future<Questao> atualizarQuestao(Questao questao) async {
    await Future.delayed(_atraso);
    final salva = questao.copyWith(
      status: StatusQuestao.emRevisao,
      motivoRecusa: '',
      exclusaoSolicitada: false,
    );
    _questoes[_indice(questao.id)] = salva;
    _registrar("Você editou '${_nome(salva)}' e reenviou para revisão");
    return salva;
  }

  @override
  Future<void> reenviarQuestao(String id) async {
    await Future.delayed(_atraso);
    final i = _indice(id);
    _questoes[i] = _questoes[i]
        .copyWith(status: StatusQuestao.emRevisao, motivoRecusa: '');
    _registrar("Você reenviou '${_nome(_questoes[i])}' para revisão");
  }

  @override
  Future<void> excluirQuestao(String id) async {
    await Future.delayed(_atraso);
    final i = _indice(id);
    if (_questoes[i].status == StatusQuestao.aprovada) {
      throw StateError('Questão aprovada não pode ser excluída direto.');
    }
    _questoes.removeAt(i);
    _notificar();
  }

  @override
  Future<void> solicitarExclusao(String id) async {
    await Future.delayed(_atraso);
    final i = _indice(id);
    _questoes[i] = _questoes[i].copyWith(exclusaoSolicitada: true);
    _registrar("Você pediu a exclusão de '${_nome(_questoes[i])}'");
  }

  // ---- Auxiliares das questões ----

  int _indice(String id) {
    final i = _questoes.indexWhere((q) => q.id == id);
    if (i < 0) throw StateError('Questão $id não encontrada.');
    return i;
  }

  String _nome(Questao q) => '${q.assunto} — ${q.disciplina}';

  /// Avisa a lista de questões que algo mudou.
  void _notificar() => _questoesAlteradas.add(List.unmodifiable(_questoes));

  /// Guarda uma atividade recente e avisa a lista.
  void _registrar(String descricao) {
    _atividades.insert(
      0,
      Atividade(
        id: 'a${_proximoId++}',
        descricao: descricao,
        tipo: TipoAtividade.questaoCriada,
        data: DateTime.now(),
      ),
    );
    _notificar();
  }
    // ---- Materiais (só funcionam com o Firebase) ----

  @override
  Stream<List<MaterialEstudo>> materiais() => Stream.value(const []);

  @override
  Future<void> publicarMaterial({
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  }) =>
      throw UnimplementedError('Materiais disponíveis só com o Firebase.');

  @override
  Future<void> atualizarMaterial({
    required String id,
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  }) =>
      throw UnimplementedError('Materiais disponíveis só com o Firebase.');

  @override
  Future<void> excluirMaterial(String id) =>
      throw UnimplementedError('Materiais disponíveis só com o Firebase.');




  // ---- Turmas ----

  static final _polos = [
    const Polo(
      id: 'ifma',
      nome: 'Polo IFMA',
      dias: 'Seg/Qua/Sex',
      horario: '13h20',
      turno: 'Vespertino',
    ),
    const Polo(
      id: 'centro',
      nome: 'Polo Centro',
      dias: 'Seg/Qua/Sex',
      horario: '07h00',
      turno: 'Matutino',
    ),
  ];

  // (nome, matrícula, poloId, presença, Matemática, Português)
  static const _dadosAlunos = [
    ('Ana Beatriz Costa', '2026001', 'ifma', 0.92, 8.0, 9.0),
    ('Carlos Eduardo Lima', '2026002', 'ifma', 0.78, 5.8, 6.6),
    ('Fernanda Oliveira', '2026003', 'ifma', 0.85, 8.2, 7.4),
    ('Gabriel Santos', '2026004', 'ifma', 0.60, 4.6, 5.4),
    ('Helena Moraes', '2026005', 'ifma', 0.97, 9.6, 9.2),
    ('Pedro Henrique', '2024020', 'centro', 1.00, 10.0, 9.6),
    ('Sofia Rodrigues', '2024021', 'centro', 0.83, 7.0, 7.6),
    ('Thiago Cunha', '2024022', 'centro', 0.91, 8.4, 7.6),
  ];

  late final List<Aluno> _alunos = [
    for (final (i, (nome, matricula, poloId, presenca, mat, port))
        in _dadosAlunos.indexed)
      _criarAluno(i, nome, matricula, poloId, presenca, mat, port),
  ];

  Aluno _criarAluno(int i, String nome, String matricula, String poloId,
      double presenca, double mat, double port) {
    final polo = _polos.firstWhere((p) => p.id == poloId);
    final partes = nome.toLowerCase().split(' ');
    final faltasTotais = ((1 - presenca) * 40).round();
    return Aluno.fromMap(matricula, {
      'nome': nome,
      'matricula': matricula,
      'email': '${partes.first}.${partes.last}@aluno.ifma.edu.br',
      'telefone': '(98) 9920$i-44${21 + i}',
      'dataNascimento': DateTime(2008, 3, 12).add(Duration(days: 47 * i)),
      'poloId': poloId,
      'poloNome': polo.nome,
      'poloTurno': polo.turno,
      'presenca': presenca,
      'medias': {'Matemática': mat, 'Português': port},
      'faltas': {
        'Matemática': faltasTotais ~/ 2,
        'Português': faltasTotais - faltasTotais ~/ 2,
      },
      // Quem vem mais às aulas fez mais simulados (de 14 aplicados).
      'simuladosFeitos': (presenca * 14).round(),
      'ultimoSimulado': DateTime.now().subtract(Duration(days: 2 + i)),
    });
  }

  @override
  Future<List<Polo>> polos() async {
    await Future.delayed(_atraso);
    return List.of(_polos);
  }

  @override
  Future<List<Aluno>> alunos() async {
    await Future.delayed(_atraso);
    return List.of(_alunos)..sort((a, b) => a.nome.compareTo(b.nome));
  }

  @override
  Future<List<DesempenhoMensal>> evolucao() async {
    await Future.delayed(_atraso);
    // (poloId, mês, presença, nota)
    const pontos = [
      ('ifma', 'Abr', 0.78, 6.9),
      ('ifma', 'Mai', 0.80, 7.1),
      ('ifma', 'Jun', 0.81, 7.2),
      ('ifma', 'Jul', 0.82, 7.4),
      ('centro', 'Abr', 0.88, 8.0),
      ('centro', 'Mai', 0.89, 8.1),
      ('centro', 'Jun', 0.90, 8.3),
      ('centro', 'Jul', 0.91, 8.4),
    ];
    return [
      for (final (poloId, mes, presenca, nota) in pontos)
        DesempenhoMensal(
            poloId: poloId, mes: mes, presenca: presenca, nota: nota),
    ];
  }

  @override
  Future<List<EventoAluno>> historicoDoAluno(String alunoId) async {
    await Future.delayed(_atraso);
    final aluno = _alunos.firstWhere((a) => a.id == alunoId);
    final agora = DateTime.now();
    final port = aluno.medias['Português'] ?? 0;
    DateTime diasAtras(int d) => agora.subtract(Duration(days: d));
    return [
      EventoAluno(
        id: '$alunoId-e1',
        descricao: 'Entregou lista de exercícios de Matemática',
        tipo: TipoEvento.positivo,
        data: diasAtras(4),
      ),
      if (aluno.presenca < 0.95)
        EventoAluno(
          id: '$alunoId-e2',
          descricao: 'Faltou à aula sem justificativa',
          tipo: TipoEvento.alerta,
          data: diasAtras(9),
        ),
      EventoAluno(
        id: '$alunoId-e3',
        descricao: 'Tirou ${port.toStringAsFixed(1)} no simulado de Português',
        tipo: port >= 7 ? TipoEvento.positivo : TipoEvento.alerta,
        data: diasAtras(17),
      ),
      EventoAluno(
        id: '$alunoId-e4',
        descricao: 'Matrícula confirmada no ${aluno.poloNome}',
        tipo: TipoEvento.info,
        data: diasAtras(25),
      ),
    ];
  }

  // ---- Dados iniciais ----

  List<Atividade> _atividadesIniciais() {
    final agora = DateTime.now();
    final docs = <String, Map<String, dynamic>>{
      'a1': {
        'descricao': "Questão 'Derivada de f(x) = x² + 3x' aprovada pelo admin",
        'tipo': 'questaoAprovada',
        'data': agora.subtract(const Duration(hours: 1)),
      },
      'a2': {
        'descricao': "Você criou 'Sujeito e predicado — Português'",
        'tipo': 'questaoCriada',
        'data': agora.subtract(const Duration(hours: 2)),
      },
      'a3': {
        'descricao': "Material 'Funções do 2º grau' publicado",
        'tipo': 'materialPublicado',
        'data': agora.subtract(const Duration(days: 1)),
      },
    };
    return [
      for (final doc in docs.entries) Atividade.fromMap(doc.key, doc.value),
    ];
  }

  List<Questao> _questoesIniciais() {
    final agora = DateTime.now();
    final docs = <String, Map<String, dynamic>>{
      'q1': {
        'disciplina': 'Matemática',
        'assunto': 'Equações do 2º grau',
        'nivel': 'medio',
        'tags': ['Álgebra'],
        'enunciado': 'Quais são as raízes da equação x² − 5x + 6 = 0?',
        'alternativas': ['1 e 6', '2 e 3', '−2 e −3', '0 e 5', '3 e 4'],
        'indiceCorreta': 1,
        'explicacao': 'Soma das raízes = 5 e produto = 6, logo as raízes são 2 e 3.',
        'status': 'aprovada',
        'criadaEm': agora.subtract(const Duration(days: 3)),
      },
      'q2': {
        'disciplina': 'Português',
        'assunto': 'Sujeito e predicado',
        'nivel': 'facil',
        'tags': ['Gramática'],
        'enunciado':
            "Na frase 'Os alunos do IF estudaram para o simulado', o sujeito é:",
        'alternativas': [
          'Os alunos do IF',
          'estudaram',
          'para o simulado',
          'o simulado',
          'Sujeito oculto',
        ],
        'indiceCorreta': 0,
        'status': 'emRevisao',
        'criadaEm': agora.subtract(const Duration(hours: 2)),
      },
      'q3': {
        'disciplina': 'Matemática',
        'assunto': 'Porcentagem',
        'nivel': 'facil',
        'tags': <String>[],
        'enunciado': 'Quanto é 15% de 200?',
        'alternativas': ['15', '20', '30', '35', '45'],
        'indiceCorreta': 2,
        'status': 'recusada',
        'motivoRecusa':
            'Alternativas pouco plausíveis. Revise os distratores e '
                'acrescente um contexto ao enunciado.',
        'criadaEm': agora.subtract(const Duration(days: 5)),
      },
    };
    return [
      for (final doc in docs.entries) Questao.fromMap(doc.key, doc.value),
    ]..sort((a, b) => b.criadaEm.compareTo(a.criadaEm));
  }
}
