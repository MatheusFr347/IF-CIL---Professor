import 'package:app_ifacil/models/conversores.dart';

/// Aviso publicado no mural da turma.
class PostMural {
  final String id;
  final String texto;
  final DateTime data;

  const PostMural({required this.id, required this.texto, required this.data});

  /// [id] separado do map, como vem do Firestore (doc.id + doc.data()).
  factory PostMural.fromMap(String id, Map<String, dynamic> map) => PostMural(
        id: id,
        texto: map['texto'] as String? ?? '',
        data: lerData(map['data']),
      );

  Map<String, dynamic> toMap() => {'texto': texto, 'data': data};
}
