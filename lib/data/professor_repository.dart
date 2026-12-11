import 'package:app_ifacil/models/atividade.dart';
import 'package:app_ifacil/models/post_mural.dart';
import 'package:app_ifacil/models/questao.dart';
import 'package:app_ifacil/models/resumo_turma.dart';
import 'package:app_ifacil/models/turma.dart';
import 'package:app_ifacil/models/material_estudo.dart';

/// Contrato de dados do professor. As telas só conhecem esta classe.
///
/// Hoje quem implementa é o [MockProfessorRepository] (dados fictícios).
/// Para usar Firebase:
///   1. crie `FirebaseProfessorRepository implements ProfessorRepository`;
///   2. em cada método, leia o Firestore e converta com `Model.fromMap`;
///   3. troque a instância em `data/repositorios.dart`.
/// Nenhuma tela precisa ser alterada.
abstract class ProfessorRepository {
  // ---- Início ----
  Future<ResumoTurma> resumoTurma();

  /// Aviso mais recente do mural, ou null se não houver nenhum.
  Future<PostMural?> ultimoPost();

  Future<List<Atividade>> atividadesRecentes({int limite = 5});

  // ---- Questões ----

  /// Questões do professor, mais recentes primeiro. É um Stream para a lista
  /// se atualizar sozinha (no Firestore: `.snapshots()`).
  Stream<List<Questao>> minhasQuestoes();

  /// Salva uma questão nova com status "em revisão" e devolve com o id.
  Future<Questao> enviarQuestao(Questao questao);

  /// Salva as alterações (mesmo id). Toda edição volta para "em revisão".
  Future<Questao> atualizarQuestao(Questao questao);

  /// Manda uma questão recusada de novo para revisão, sem alterar o conteúdo.
  Future<void> reenviarQuestao(String id);

  /// Apaga de vez. Só para questões que ainda não foram aprovadas.
  Future<void> excluirQuestao(String id);

  /// Questão aprovada já está no banco: o professor só pode pedir ao admin.
  Future<void> solicitarExclusao(String id);

  // ---- Materiais ----
   
  /// Materiais publicados, mais recentes primeiro (atualiza sozinho).
  Stream<List<MaterialEstudo>> materiais();

  /// Publica um material novo (link) em nome do professor logado.
  /// [videoUrl] é o vídeo de apoio opcional ('' = sem vídeo).
  Future<void> publicarMaterial({
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  });

  /// Salva as alterações de um material do professor (mesmo id).
  /// [videoUrl] vazio remove o vídeo de apoio.
  Future<void> atualizarMaterial({
    required String id,
    required String titulo,
    required String disciplina,
    required String descricao,
    required String url,
    String videoUrl = '',
  });

  /// Exclui um material. Só o autor consegue (garantido pelas regras).
  Future<void> excluirMaterial(String id);



  // ---- Turmas ----
  Future<List<Polo>> polos();

  /// Todos os alunos do professor, em ordem alfabética.
  Future<List<Aluno>> alunos();

  /// Presença e nota média de cada polo, mês a mês.
  Future<List<DesempenhoMensal>> evolucao();

  /// Histórico de atividades do aluno, mais recentes primeiro.
  Future<List<EventoAluno>> historicoDoAluno(String alunoId);
}
