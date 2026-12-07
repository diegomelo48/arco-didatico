class Docente {
  final String id;
  final String nome;
  final String formacao;
  final String email;
  final String foto;

  Docente({
    required this.id,
    required this.nome,
    required this.formacao,
    required this.email,
    required this.foto,
  });

  factory Docente.fromMap(String id, Map<String, dynamic> map) {
    return Docente(
      id: id,
      nome: map['nome'] ?? '',
      formacao: map['formacao'] ?? '',
      email: map['email'] ?? '',
      foto: map['foto'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'formacao': formacao,
      'email': email,
      'foto': foto,
    };
  }

  @override
  String toString() => '$nome $email';
}
