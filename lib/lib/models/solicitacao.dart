class SolicitacaoStatus {
  static const pendente = 'pendente';
  static const aceita = 'aceita';
  static const recusada = 'recusada';
}

class Solicitacao {
  final String id;
  final String arcoId;
  final String docenteId;
  final String nomeArco;
  final String status;

  Solicitacao({
    required this.id,
    required this.arcoId,
    required this.docenteId,
    required this.nomeArco,
    required this.status,
  });

  factory Solicitacao.fromMap(String id, Map<String, dynamic> map) {
    return Solicitacao(
      id: id,
      arcoId: map['arcoId'] ?? '',
      docenteId: map['docenteId'] ?? '',
      nomeArco: map['nomeArco'] ?? '',
      status: map['status'] ?? SolicitacaoStatus.pendente,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'arcoId': arcoId,
      'docenteId': docenteId,
      'nomeArco': nomeArco,
      'status': status,
    };
  }

  @override
  String toString() => 'NOME ARCO: $nomeArco';
}
