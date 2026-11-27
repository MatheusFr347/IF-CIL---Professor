import 'package:app_ifacil/models/conversores.dart';

/// Números gerais da turma exibidos no Início.
class ResumoTurma {
  final int alunos;
  final double presenca; // de 0 a 1 (0.86 = 86%)
  final double notaMedia; // de 0 a 10
  final Map<String, int> alunosPorPolo; // nome do polo -> nº de alunos

  const ResumoTurma({
    required this.alunos,
    required this.presenca,
    required this.notaMedia,
    this.alunosPorPolo = const {},
  });

  factory ResumoTurma.fromMap(Map<String, dynamic> map) => ResumoTurma(
        alunos: lerInt(map['alunos']),
        presenca: lerDouble(map['presenca']),
        notaMedia: lerDouble(map['notaMedia']),
        alunosPorPolo: {
          for (final e in (map['alunosPorPolo'] as Map? ?? const {}).entries)
            e.key as String: lerInt(e.value),
        },
      );

  Map<String, dynamic> toMap() => {
        'alunos': alunos,
        'presenca': presenca,
        'notaMedia': notaMedia,
        'alunosPorPolo': alunosPorPolo,
      };
}
