import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFotoPerfil(String uid, File foto) async {
    final ref = _storage.ref().child('fotos_perfil/$uid.jpg');
    await ref.putFile(foto);
    return ref.getDownloadURL();
  }

  Future<void> apagarFotoPerfil(String uid) async {
    try {
      await _storage.ref().child('fotos_perfil/$uid.jpg').delete();
    } catch (_) {
      // usuário pode não ter foto (campo opcional no cadastro)
    }
  }

  /// Equivale a ControllerArquivo.up() — upload de PDF de uma etapa.
  Future<String> uploadArquivoEtapa({
    required String arcoId,
    required String etapaOrdem,
    required File arquivo,
    required String nomeArquivo,
  }) async {
    final ref = _storage.ref().child('arcos/$arcoId/etapas/$etapaOrdem/$nomeArquivo');
    await ref.putFile(arquivo);
    return ref.getDownloadURL();
  }

  Future<void> apagarArquivo(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // arquivo já pode não existir mais no Storage; segue o fluxo
    }
  }
}
