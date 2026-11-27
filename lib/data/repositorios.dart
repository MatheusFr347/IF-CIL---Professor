import 'package:app_ifacil/data/mock_professor_repository.dart';
import 'package:app_ifacil/data/professor_repository.dart';

/// Ponto único de troca da fonte de dados.
/// Quando o Firebase estiver pronto: `= FirebaseProfessorRepository();`
final ProfessorRepository professorRepo = MockProfessorRepository();
