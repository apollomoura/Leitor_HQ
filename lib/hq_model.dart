class HqModel {
  final String id;
  final String titulo;
  final String caminhoArquivo;
  final String caminhoCapa;
  int paginaAtual;
  final int totalPaginas;

  HqModel({
    required this.id,
    required this.titulo,
    required this.caminhoArquivo,
    required this.caminhoCapa,
    this.paginaAtual = 0,
    required this.totalPaginas,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'caminhoArquivo': caminhoArquivo,
      'caminhoCapa': caminhoCapa,
      'paginaAtual': paginaAtual,
      'totalPaginas': totalPaginas,
    };
  }

  factory HqModel.fromJson(Map<String, dynamic> json) {
    return HqModel(
      id: json['id'],
      titulo: json['titulo'],
      caminhoArquivo: json['caminhoArquivo'],
      caminhoCapa: json['caminhoCapa'],
      paginaAtual: json['paginaAtual'] ?? 0,
      totalPaginas: json['totalPaginas'] ?? 1,
    );
  }
}