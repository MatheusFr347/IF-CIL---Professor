import 'package:app_ifacil/models/conversores.dart';

enum TipoAtividade { questaoAprovada, questaoCriada, materialPublicado }

/// Item da lista "Atividades recentes" do professor.
class Atividade {
  final String id;
  final String descricao;
  final TipoAtividade tipo;
  final DateTime data;

  const Atividade({
    required this.id,
    required this.descricao,
    required this.tipo,
    required this.data,
  });

  factory Atividade.fromMap(String id, Map<String, dynamic> map) => Atividade(
        id: id,
        descricao: map['descricao'] as String? ?? '',
        tipo: TipoAtividade.values.byName(map['tipo'] as String),
        data: lerData(map['data']),
      );

  Map<String, dynamic> toMap() => {
        'descricao': descricao,
        'tipo': tipo.name,
        'data': data,
      };
}
