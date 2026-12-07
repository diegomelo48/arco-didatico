class Arquivo {
  final String id;
  final String nome;
  final String url;
  final String etapaOrdem;
  final String arcoId;

  Arquivo({
    required this.id,
    required this.nome,
    required this.url,
    required this.etapaOrdem,
    required this.arcoId,
  });

  factory Arquivo.fromMap(String id, Map<String, dynamic> map) {
    return Arquivo(
      id: id,
      nome: map['nome'] ?? '',
      url: map['url'] ?? '',
      etapaOrdem: map['etapaOrdem'] ?? '',
      arcoId: map['arcoId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'url': url,
      'etapaOrdem': etapaOrdem,
      'arcoId': arcoId,
    };
  }

  @override
  String toString() => nome;
}
