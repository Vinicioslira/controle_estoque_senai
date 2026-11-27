
class MaterialEstoque {
  final String id;
  String nome;
  int quantidade;
  int quantidadeMinima;

  MaterialEstoque({
    required this.id,
    required this.nome,
    required this.quantidade,
    required this.quantidadeMinima,
  });

  bool get estoqueBaixo =>
      quantidade > 0 && quantidade <= quantidadeMinima;

  bool get semEstoque => quantidade <= 0;

  // Converter material para JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'quantidade': quantidade,
      'quantidadeMinima': quantidadeMinima,
    };
  }

  // Criar material a partir de JSON
  factory MaterialEstoque.fromJson(Map<String, dynamic> json) {
    return MaterialEstoque(
      id: json['id'].toString(),
      nome: json['nome'] as String,
      quantidade: json['quantidade'] as int,
      quantidadeMinima: json['quantidadeMinima'] as int,
    );
  }
}

