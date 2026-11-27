/// Listas fixas do banco de questões (disciplinas do seletivo do IF).
///
/// Se um dia essas listas forem para o Firebase, basta carregá-las no
/// repositório; as telas continuam lendo os mesmos nomes.
class Catalogo {
  static const totalAlternativas = 5; // A a E
  static const maxTags = 5;

  static const assuntosPorDisciplina = {
    'Matemática': [
      'Conjuntos numéricos',
      'Razão e proporção',
      'Porcentagem',
      'Equações do 1º grau',
      'Equações do 2º grau',
      'Funções',
      'Geometria plana',
      'Estatística básica',
    ],
    'Português': [
      'Interpretação de texto',
      'Ortografia e acentuação',
      'Classes de palavras',
      'Sujeito e predicado',
      'Concordância',
      'Pontuação',
      'Figuras de linguagem',
    ],
  };

  static const sugestoesTags = {
    'Matemática': ['Álgebra', 'Geometria', 'Funções', 'Estatística'],
    'Português': ['Gramática', 'Interpretação', 'Literatura', 'Semântica'],
  };

  static List<String> get disciplinas => assuntosPorDisciplina.keys.toList();
}
