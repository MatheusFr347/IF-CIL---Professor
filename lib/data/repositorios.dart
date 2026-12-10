
import 'package:app_ifacil/data/firebase_professor_repository.dart';

import 'package:app_ifacil/data/professor_repository.dart';

/// Ponto único de troca da fonte de dados.
/// Quando o Firebase estiver pronto: `= FirebaseProfessorRepository();`
final ProfessorRepository professorRepo = FirebaseProfessorRepository();
