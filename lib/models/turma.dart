import 'package:app_ifacil/models/conversores.dart';

/// Local/turma onde as aulas acontecem.
class Polo {
  final String id;
  final String nome;
  final String dias; // ex.: "Seg/Qua/Sex"
  final String horario; // ex.: "13h20"
  final String turno; // ex.: "Vespertino"

  const Polo({
    required this.id,
    required this.nome,
    required this.dias,
    required this.horario,
    required this.turno,
  });

  factory Polo.fromMap(String id, Map<String, dynamic> map) => Polo(
        id: id,
        nome: map['nome'] as String? ?? '',
        dias: map['dias'] as String? ?? '',
        horario: map['horario'] as String? ?? '',
        turno: map['turno'] as String? ?? '',
      );

  Map<String, dynamic> toMap() =>
      {'nome': nome, 'dias': dias, 'horario': horario, 'turno': turno};
}

/// Aluno com contato e desempenho consolidado.
class Aluno {
  final String id;
  final String nome;
  final String matricula;
  final String email;
  final String telefone;
  final DateTime? dataNascimento;
  // Dados do polo repetidos de propósito (comum no Firestore: evita outra busca).
  final String poloId;
  final String poloNome;
  final String poloTurno;
  final double presenca; // de 0 a 1
  final Map<String, double> medias; // disciplina -> média (0 a 10)
  final Map<String, int> faltas; // disciplina -> nº de faltas
  final int simuladosFeitos;
  final DateTime? ultimoSimulado;

  const Aluno({
    required this.id,
    required this.nome,
    required this.matricula,
    this.email = '',
    this.telefone = '',
    this.dataNascimento,
    required this.poloId,
    required this.poloNome,
    this.poloTurno = '',
    required this.presenca,
    required this.medias,
    this.faltas = const {},
    this.simuladosFeitos = 0,
    this.ultimoSimulado,
  });

  /// Média de todas as disciplinas.
  double get notaMedia => medias.isEmpty
      ? 0
      : medias.values.reduce((a, b) => a + b) / medias.length;

  factory Aluno.fromMap(String id, Map<String, dynamic> map) => Aluno(
        id: id,
        nome: map['nome'] as String? ?? '',
        matricula: map['matricula'] as String? ?? '',
        email: map['email'] as String? ?? '',
        telefone: map['telefone'] as String? ?? '',
        dataNascimento: map['dataNascimento'] == null
            ? null
            : lerData(map['dataNascimento']),
        poloId: map['poloId'] as String? ?? '',
        poloNome: map['poloNome'] as String? ?? '',
        poloTurno: map['poloTurno'] as String? ?? '',
        presenca: lerDouble(map['presenca']),
        medias: {
          for (final e in (map['medias'] as Map? ?? const {}).entries)
            e.key as String: lerDouble(e.value),
        },
        faltas: {
          for (final e in (map['faltas'] as Map? ?? const {}).entries)
            e.key as String: lerInt(e.value),
        },
        simuladosFeitos: lerInt(map['simuladosFeitos']),
        ultimoSimulado: map['ultimoSimulado'] == null
            ? null
            : lerData(map['ultimoSimulado']),
      );

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'matricula': matricula,
        'email': email,
        'telefone': telefone,
        'dataNascimento': dataNascimento,
        'poloId': poloId,
        'poloNome': poloNome,
        'poloTurno': poloTurno,
        'presenca': presenca,
        'medias': medias,
        'faltas': faltas,
        'simuladosFeitos': simuladosFeitos,
        'ultimoSimulado': ultimoSimulado,
      };
}

/// Um ponto do gráfico de evolução (de um polo, em um mês).
class DesempenhoMensal {
  final String poloId;
  final String mes; // rótulo curto: "Abr"
  final double presenca; // 0 a 1
  final double nota; // 0 a 10

  const DesempenhoMensal({
    required this.poloId,
    required this.mes,
    required this.presenca,
    required this.nota,
  });

  factory DesempenhoMensal.fromMap(Map<String, dynamic> map) =>
      DesempenhoMensal(
        poloId: map['poloId'] as String? ?? '',
        mes: map['mes'] as String? ?? '',
        presenca: lerDouble(map['presenca']),
        nota: lerDouble(map['nota']),
      );

  Map<String, dynamic> toMap() =>
      {'poloId': poloId, 'mes': mes, 'presenca': presenca, 'nota': nota};
}

enum TipoEvento { positivo, alerta, info }

/// Item do histórico de atividades do aluno.
class EventoAluno {
  final String id;
  final String descricao;
  final TipoEvento tipo;
  final DateTime data;

  const EventoAluno({
    required this.id,
    required this.descricao,
    required this.tipo,
    required this.data,
  });

  factory EventoAluno.fromMap(String id, Map<String, dynamic> map) =>
      EventoAluno(
        id: id,
        descricao: map['descricao'] as String? ?? '',
        tipo: TipoEvento.values.byName(map['tipo'] as String),
        data: lerData(map['data']),
      );

  Map<String, dynamic> toMap() =>
      {'descricao': descricao, 'tipo': tipo.name, 'data': data};
}
