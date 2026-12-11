import 'package:app_ifacil/models/conversores.dart';

//tipo do material de estudo
enum TipoMaterial {
 
  arquivo('Arquivo'), // Google Drive, PDF…
  video('Vídeo'), // YouTube
  link('Link'); // qualquer outro site

  const TipoMaterial(this.rotulo);
  final String rotulo;

  /// Olha o endereço e decide o tipo.
  static TipoMaterial detectar(String url) {
    final u = url.toLowerCase();
    if (u.contains('youtube.com') || u.contains('youtu.be')) return video;
    if (u.contains('drive.google.com') ||
        u.contains('docs.google.com') ||
        u.endsWith('.pdf')) {
      return arquivo;
    }
    return link;
  }
}

/// Material de estudo publicado pelo professor.
class MaterialEstudo {
  final String id;
  final String titulo;
  final String disciplina;
  final String descricao;
  final String url;

  /// Vídeo de apoio opcional (YouTube, Drive...). '' = sem vídeo.
  final String videoUrl;
  final TipoMaterial tipo;
  final String autorId;
  final String autorNome;
  final DateTime data;

  const MaterialEstudo({
    required this.id,
    required this.titulo,
    required this.disciplina,
    this.descricao = '',
    required this.url,
    this.videoUrl = '',
    required this.tipo,
    required this.autorId,
    this.autorNome = '',
    required this.data,
  });

  factory MaterialEstudo.fromMap(String id, Map<String, dynamic> map) =>
      MaterialEstudo(
        id: id,
        titulo: map['titulo'] as String? ?? '',
        disciplina: map['disciplina'] as String? ?? '',
        descricao: map['descricao'] as String? ?? '',
        url: map['url'] as String? ?? '',
        videoUrl: map['videoUrl'] as String? ?? '',
        tipo: TipoMaterial.values.asNameMap()[map['tipo']] ?? TipoMaterial.link,
        autorId: map['autorId'] as String? ?? '',
        autorNome: map['autorNome'] as String? ?? '',
        data: lerData(map['data']),
      );
}
