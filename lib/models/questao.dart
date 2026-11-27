import 'package:app_ifacil/models/conversores.dart';

enum NivelQuestao {
  facil('Fácil'),
  medio('Médio'),
  dificil('Difícil');

  const NivelQuestao(this.rotulo);
  final String rotulo;
}

enum StatusQuestao {
  emRevisao('Em revisão'),
  aprovada('Aprovada'),
  recusada('Recusada');

  const StatusQuestao(this.rotulo);
  final String rotulo;
}

/// Questão de múltipla escolha criada pelo professor.
class Questao {
  final String id; // vazio enquanto não foi salva
  final String disciplina;
  final String assunto;
  final NivelQuestao nivel;
  final List<String> tags;
  final String enunciado;
  final List<String> alternativas;
  final int indiceCorreta; // posição em [alternativas] (0 = A)
  final String explicacao; // resolução opcional ('' = sem explicação)
  final StatusQuestao status;
  final String motivoRecusa; // preenchido pelo admin quando recusa
  final bool exclusaoSolicitada; // professor pediu para tirar uma aprovada
  final DateTime criadaEm;

  Questao({
    this.id = '',
    required this.disciplina,
    required this.assunto,
    required this.nivel,
    this.tags = const [],
    required this.enunciado,
    required this.alternativas,
    required this.indiceCorreta,
    this.explicacao = '',
    this.status = StatusQuestao.emRevisao,
    this.motivoRecusa = '',
    this.exclusaoSolicitada = false,
    DateTime? criadaEm,
  }) : criadaEm = criadaEm ?? DateTime.now();

  Questao copyWith({
    String? id,
    StatusQuestao? status,
    String? motivoRecusa,
    bool? exclusaoSolicitada,
  }) =>
      Questao(
        id: id ?? this.id,
        disciplina: disciplina,
        assunto: assunto,
        nivel: nivel,
        tags: tags,
        enunciado: enunciado,
        alternativas: alternativas,
        indiceCorreta: indiceCorreta,
        explicacao: explicacao,
        status: status ?? this.status,
        motivoRecusa: motivoRecusa ?? this.motivoRecusa,
        exclusaoSolicitada: exclusaoSolicitada ?? this.exclusaoSolicitada,
        criadaEm: criadaEm,
      );

  factory Questao.fromMap(String id, Map<String, dynamic> map) => Questao(
        id: id,
        disciplina: map['disciplina'] as String? ?? '',
        assunto: map['assunto'] as String? ?? '',
        nivel: NivelQuestao.values.byName(map['nivel'] as String),
        tags: List<String>.from(map['tags'] as List? ?? const []),
        enunciado: map['enunciado'] as String? ?? '',
        alternativas: List<String>.from(map['alternativas'] as List? ?? const []),
        indiceCorreta: lerInt(map['indiceCorreta']),
        explicacao: map['explicacao'] as String? ?? '',
        status: StatusQuestao.values.byName(map['status'] as String),
        motivoRecusa: map['motivoRecusa'] as String? ?? '',
        exclusaoSolicitada: map['exclusaoSolicitada'] as bool? ?? false,
        criadaEm: lerData(map['criadaEm']),
      );

  Map<String, dynamic> toMap() => {
        'disciplina': disciplina,
        'assunto': assunto,
        'nivel': nivel.name,
        'tags': tags,
        'enunciado': enunciado,
        'alternativas': alternativas,
        'indiceCorreta': indiceCorreta,
        'explicacao': explicacao,
        'status': status.name,
        'motivoRecusa': motivoRecusa,
        'exclusaoSolicitada': exclusaoSolicitada,
        'criadaEm': criadaEm,
      };
}
