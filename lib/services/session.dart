import 'package:flutter/foundation.dart';

/// Mantém em memória os dados do usuário logado durante a sessão do app.
/// Substitui o uso de SharedPreferences do app Android original
/// (TOKENAPI, ID, NOME, EMAIL, FOTO, tipo_login, etc.) — aqui o "token"
/// é gerenciado automaticamente pelo FirebaseAuth.
class Session extends ChangeNotifier {
  String? uid;
  String? tipoLogin; // 'docente' ou 'discente'
  String? nome;
  String? email;
  String? foto;
  String? formacaoOuInstituicao;

  bool get logado => uid != null;
  bool get isDocente => tipoLogin == 'docente';
  bool get isDiscente => tipoLogin == 'discente';

  void set({
    required String uid,
    required String tipoLogin,
    required String nome,
    required String email,
    required String foto,
    required String formacaoOuInstituicao,
  }) {
    this.uid = uid;
    this.tipoLogin = tipoLogin;
    this.nome = nome;
    this.email = email;
    this.foto = foto;
    this.formacaoOuInstituicao = formacaoOuInstituicao;
    notifyListeners();
  }

  void clear() {
    uid = null;
    tipoLogin = null;
    nome = null;
    email = null;
    foto = null;
    formacaoOuInstituicao = null;
    notifyListeners();
  }
}
