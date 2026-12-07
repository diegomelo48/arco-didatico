class Discente {
  final String id;
  final String nome;
  final String instituicao;
  final String email;
  final String foto;
  bool checked;

  Discente({
    required this.id,
    required this.nome,
    required this.instituicao,
    required this.email,
    required this.foto,
    this.checked = false,
  });

  factory Discente.fromMap(String id, Map<String, dynamic> map) {
    return Discente(
      id: id,
      nome: map['nome'] ?? '',
      instituicao: map['instituicao'] ?? '',
      email: map['email'] ?? '',
      foto: map['foto'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'instituicao': instituicao,
      'email': email,
      'foto': foto,
    };
  }

  @override
  String toString() => 'Nome: $nome / Instituição: $instituicao';

  @override
  bool operator ==(Object other) => other is Discente && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
