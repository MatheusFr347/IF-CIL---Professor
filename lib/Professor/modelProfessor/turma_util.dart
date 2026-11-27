import 'package:app_ifacil/data/catalogo.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/pallete.dart';
import 'package:app_ifacil/utils/helpers.dart';
import 'package:app_ifacil/widgets/graficos.dart';
import 'package:flutter/material.dart';

// Cálculos e cores usados nas telas de Turmas, Polo e Aluno.

const _coresDisciplinas = [Pallete.greenColor, Pallete.chartColor];

/// Uma série por disciplina do catálogo (Matemática verde, Português roxo).
final seriesDisciplinas = [
  for (final (i, d) in Catalogo.disciplinas.indexed)
    SerieGrafico(d, _coresDisciplinas[i % _coresDisciplinas.length]),
];

/// Média de uma disciplina num grupo de alunos.
double mediaDisciplina(Iterable<Aluno> alunos, String disciplina) =>
    media(alunos.map((a) => a.medias[disciplina]).whereType<double>());

/// Médias do grupo na ordem de [seriesDisciplinas] (para o gráfico de barras).
List<double> notasPorDisciplina(Iterable<Aluno> alunos) => [
      for (final d in Catalogo.disciplinas) mediaDisciplina(alunos, d),
    ];

/// Cor de cada polo nos gráficos (pela posição na lista de polos).
/// Roxo e verde, como no Figma; repete se houver mais polos.
const _coresPolos = [Pallete.greenColor, Pallete.chartColor];

Color corDoPolo(int indice) => _coresPolos[indice % _coresPolos.length];
