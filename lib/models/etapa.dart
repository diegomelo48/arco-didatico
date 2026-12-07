/// As 5 etapas fixas de todo Arco, na ordem original do app Android.
const List<String> nomesEtapas = [
  'OBSERVAÇÃO DA REALIDADE',
  'PONTOS CHAVES',
  'TEORIZAÇÃO',
  'HIPÓTESES DE SOLUÇÃO',
  'APLICAÇÃO A REALIDADE',
];

/// Status possíveis de uma etapa.
class EtapaStatus {
  static const bloqueada = 'BLOQUEADA';
  static const emAndamento = 'EM_ANDAMENTO';
  static const enviada = 'ENVIADA';
  static const aprovada = 'APROVADA';
  static const ajustar = 'AJUSTAR';
}

class Etapa {
  final int ordem; // 1 a 5
  final String nome;
  final String resumo;
  final String status;
  final String arcoId;

  Etapa({
    required this.ordem,
    required this.nome,
    required this.resumo,
    required this.status,
    required this.arcoId,
  });

  /// O id do documento no Firestore é a própria ordem (1..5) como string.
  String get id => ordem.toString();

  factory Etapa.fromMap(Map<String, dynamic> map, String arcoId) {
    return Etapa(
      ordem: map['ordem'] ?? 1,
      nome: map['nome'] ?? '',
      resumo: map['resumo'] ?? '',
      status: map['status'] ?? EtapaStatus.bloqueada,
      arcoId: arcoId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ordem': ordem,
      'nome': nome,
      'resumo': resumo,
      'status': status,
    };
  }
}
