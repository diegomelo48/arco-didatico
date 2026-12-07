import 'package:cloud_firestore/cloud_firestore.dart';

class Mensagem {
  final String id;
  final String texto;
  final String idAutor;
  final String nomeAutor;
  final String emailAutor;
  final DateTime data;
  final String arcoId;

  Mensagem({
    required this.id,
    required this.texto,
    required this.idAutor,
    required this.nomeAutor,
    required this.emailAutor,
    required this.data,
    required this.arcoId,
  });

  factory Mensagem.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['data'];
    return Mensagem(
      id: id,
      texto: map['texto'] ?? '',
      idAutor: map['idAutor'] ?? '',
      nomeAutor: map['nomeAutor'] ?? '',
      emailAutor: map['emailAutor'] ?? '',
      data: ts is Timestamp ? ts.toDate() : DateTime.now(),
      arcoId: map['arcoId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'texto': texto,
      'idAutor': idAutor,
      'nomeAutor': nomeAutor,
      'emailAutor': emailAutor,
      'data': FieldValue.serverTimestamp(),
      'arcoId': arcoId,
    };
  }
}
