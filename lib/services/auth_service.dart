import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'session.dart';
import 'storage_service.dart';

class AuthException implements Exception {
  final String mensagem;
  AuthException(this.mensagem);
  @override
  String toString() => mensagem;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StorageService _storage = StorageService();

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
    required File foto,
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
    required File foto,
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
    required File foto,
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

    final fotoUrl = await _storage.uploadFotoPerfil(uid, foto);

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
      case 'weak-password':
        return 'Senha muito fraca (mínimo 6 caracteres).';
      case 'invalid-email':
        return 'Email inválido.';
      default:
        return e.message ?? 'Erro de autenticação.';
    }
  }
}
