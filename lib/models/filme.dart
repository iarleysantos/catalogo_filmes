class Filme {
  final String id;
  final String titulo;
  final String diretor;
  final String anoLancamento;
  final String pontuacao;
  final String descricao;
  final String posterUrl;

  Filme({
    required this.id,
    required this.titulo,
    required this.diretor,
    required this.anoLancamento,
    required this.pontuacao,
    required this.descricao,
    required this.posterUrl,
  });

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: json['id'] ?? '',
      titulo: json['title'] ?? 'Título desconhecido',
      diretor: json['director'] ?? 'Não informado',
      anoLancamento: json['release_date'] ?? '-',
      pontuacao: json['rt_score'] ?? '0',
      descricao: json['description'] ?? 'Sem sinopse disponível.',
      posterUrl: json['image'] ?? '',
    );
  }
}