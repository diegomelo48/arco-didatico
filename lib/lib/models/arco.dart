class Arco {
  final String id;
  final String nome;
  final String status;
  final String idCriador;
  final String docenteId;
  final bool compartilhado;
  final List<String> discentesIds;

  Arco({
    required this.id,
    required this.nome,
    required this.status,
    required this.idCriador,
    required this.docenteId,
    required this.compartilhado,
    required this.discentesIds,
  });

  factory Arco.fromMap(String id, Map<String, dynamic> map) {
    return Arco(
      id: id,
      nome: map['nome'] ?? '',
      status: map['status'] ?? '',
      idCriador: map['idCriador'] ?? '',
      docenteId: map['docenteId'] ?? '',
      compartilhado: map['compartilhado'] ?? false,
      discentesIds: List<String>.from(map['discentesIds'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'status': status,
      'idCriador': idCriador,
      'docenteId': docenteId,
      'compartilhado': compartilhado,
      'discentesIds': discentesIds,
    };
  }

  /// Reproduz UtilArco.verificarPermissao do app original:
  /// só quem criou o Arco (e apenas em área não-restrita) pode editar/excluir.
  bool verificarPermissao(String usuarioId, bool acessoRestrito) {
    return idCriador == usuarioId && !acessoRestrito;
  }
}
