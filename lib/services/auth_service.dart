import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'session.dart';
import '../utils/foto_utils.dart';

class AuthException implements Exception {
  final String mensagem;
  AuthException(this.mensagem);
  @override
  String toString() => mensagem;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Faz login e carrega o perfil (docente ou discente) na [session].
  /// Equivale a ControllerLogin.logar() do app original.
  Future<void> logar(Session session, String email, String senha) async {
    if (email.isEmpty || senha.isEmpty) {
      throw AuthException('Preencha todos os campos!');
    }

    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(email: email, password: senha);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemErro(e));
    }

    final uid = cred.user!.uid;

    final usuarioDoc = await _db.collection('usuarios').doc(uid).get();
    if (!usuarioDoc.exists) {
      throw AuthException('Usuário sem cadastro completo. Contate o suporte.');
    }
    final tipo = usuarioDoc.data()!['tipo'] as String;

    final perfilDoc = await _db.collection(tipo == 'docente' ? 'docentes' : 'discentes').doc(uid).get();
    if (!perfilDoc.exists) {
      throw AuthException('Perfil não encontrado.');
    }
    final dados = perfilDoc.data()!;

    session.set(
      uid: uid,
      tipoLogin: tipo,
      nome: dados['nome'] ?? '',
      email: dados['email'] ?? '',
      foto: dados['foto'] ?? '',
      formacaoOuInstituicao: tipo == 'docente' ? (dados['formacao'] ?? '') : (dados['instituicao'] ?? ''),
    );
  }

  /// Cadastra um novo docente. Equivale a cadastarDocente() via Retrofit.
  Future<void> cadastrarDocente({
    required Session session,
    required String nome,
    required String formacao,
    required String email,
    required String senha,
    File? foto,
  }) async {
    await _cadastrar(
      session: session,
      tipo: 'docente',
      nome: nome,
      formacaoOuInstituicao: formacao,
      email: email,
      senha: senha,
      foto: foto,
    );
  }

  /// Cadastra um novo discente. Equivale a cadastarDiscente() via Retrofit.
  Future<void> cadastrarDiscente({
    required Session session,
    required String nome,
    required String instituicao,
    required String email,
    required String senha,
    File? foto,
  }) async {
    await _cadastrar(
      session: session,
      tipo: 'discente',
      nome: nome,
      formacaoOuInstituicao: instituicao,
      email: email,
      senha: senha,
      foto: foto,
    );
  }

  Future<void> _cadastrar({
    required Session session,
    required String tipo,
    required String nome,
    required String formacaoOuInstituicao,
    required String email,
    required String senha,
    File? foto,
  }) async {
    if ([nome, formacaoOuInstituicao, email, senha].any((s) => s.isEmpty)) {
      throw AuthException('Preencha todos os campos!');
    }

    UserCredential cred;
    try {
      cred = await _auth.createUserWithEmailAndPassword(email: email, password: senha);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemErro(e));
    }

    final uid = cred.user!.uid;

    final fotoUrl = foto != null ? await fotoParaBase64(foto) : '';

    final dados = {
      'nome': nome,
      'email': email,
      'foto': fotoUrl,
      if (tipo == 'docente') 'formacao': formacaoOuInstituicao,
      if (tipo == 'discente') 'instituicao': formacaoOuInstituicao,
    };

    await _db.collection(tipo == 'docente' ? 'docentes' : 'discentes').doc(uid).set(dados);
    await _db.collection('usuarios').doc(uid).set({'tipo': tipo});

    session.set(
      uid: uid,
      tipoLogin: tipo,
      nome: nome,
      email: email,
      foto: fotoUrl,
      formacaoOuInstituicao: formacaoOuInstituicao,
    );
  }

  /// Equivale a ControllerRecuperarSenha.recuperarSenha().
  Future<void> recuperarSenha(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemErro(e));
    }
  }

  /// Atualiza nome, instituição/formação e (opcionalmente) a foto do usuário
  /// logado. Se [novaFoto] for informada ela substitui a atual; se
  /// [removerFoto] for true a foto é apagada. O email não é alterado aqui.
  Future<void> atualizarPerfil({
    required Session session,
    required String nome,
    required String formacaoOuInstituicao,
    File? novaFoto,
    bool removerFoto = false,
  }) async {
    final uid = session.uid;
    if (uid == null) throw AuthException('Nenhum usuário logado.');
    if (nome.trim().isEmpty || formacaoOuInstituicao.trim().isEmpty) {
      throw AuthException('Preencha todos os campos!');
    }

    final docente = session.isDocente;
    String fotoFinal = session.foto ?? '';
    if (novaFoto != null) {
      fotoFinal = await fotoParaBase64(novaFoto);
    } else if (removerFoto) {
      fotoFinal = '';
    }

    await _db.collection(docente ? 'docentes' : 'discentes').doc(uid).update({
      'nome': nome.trim(),
      docente ? 'formacao' : 'instituicao': formacaoOuInstituicao.trim(),
      'foto': fotoFinal,
    });

    session.set(
      uid: uid,
      tipoLogin: session.tipoLogin!,
      nome: nome.trim(),
      email: session.email ?? '',
      foto: fotoFinal,
      formacaoOuInstituicao: formacaoOuInstituicao.trim(),
    );
  }

  /// Exclui definitivamente a conta do usuário logado: reautentica com a senha,
  /// apaga foto, vínculos com arcos, documentos de perfil e, por fim, o usuário
  /// do Firebase Auth.
  Future<void> excluirConta(Session session, String senha) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw AuthException('Nenhum usuário logado.');
    }
    if (senha.isEmpty) {
      throw AuthException('Informe sua senha para confirmar.');
    }

    // 1) Reautentica (o Firebase exige login recente para excluir a conta)
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: senha),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensagemErro(e));
    }

    final uid = user.uid;
    final tipo = session.tipoLogin ?? 'discente';

    // 2) Remove o discente dos arcos em que participa
    if (tipo == 'discente') {
      final arcos = await _db.collection('arcos').where('discentesIds', arrayContains: uid).get();
      for (final doc in arcos.docs) {
        await doc.reference.update({'discentesIds': FieldValue.arrayRemove([uid])});
      }
    }

    // 3) Solicitações pendentes endereçadas ao docente
    if (tipo == 'docente') {
      final solicitacoes =
          await _db.collection('solicitacoes').where('docenteId', isEqualTo: uid).get();
      for (final doc in solicitacoes.docs) {
        await doc.reference.delete();
      }
    }

    // 4) Documentos do usuário (a foto fica dentro do próprio documento)
    await _db.collection(tipo == 'docente' ? 'docentes' : 'discentes').doc(uid).delete();
    await _db.collection('usuarios').doc(uid).delete();

    // 5) Por fim, o usuário do Auth
    await user.delete();
    session.clear();
  }

  /// Equivale a ControllerLogin.logout().
  Future<void> logout(Session session) async {
    await _auth.signOut();
    session.clear();
  }

  String _mensagemErro(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Usuário não encontrado.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou senha incorretos.';
      case 'email-already-in-use':
        return 'Já existe um cadastro com este email. Faça login!';
      case 'requires-recent-login':
        return 'Faça login novamente para concluir esta ação.';
      case 'weak-password':
        return 'Senha muito fraca (mínimo 6 caracteres).';
      case 'invalid-email':
        return 'Email inválido.';
      default:
        return e.message ?? 'Erro de autenticação.';
    }
  }
}
