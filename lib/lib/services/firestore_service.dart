import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/arco.dart';
import '../models/arquivo.dart';
import '../models/discente.dart';
import '../models/docente.dart';
import '../models/etapa.dart';
import '../models/mensagem.dart';
import '../models/solicitacao.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------------------------------------------------------------
  // ARCOS  (equivalente a ArcoDAO + trechos de ControllerArco)
  // ---------------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _arcos => _db.collection('arcos');

  Stream<List<Arco>> meusArcosDiscente(String discenteId) {
    return _arcos
        .where('discentesIds', arrayContains: discenteId)
        .snapshots()
        .map((s) => s.docs.map((d) => Arco.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Arco>> meusArcosDocente(String docenteId) {
    return _arcos
        .where('docenteId', isEqualTo: docenteId)
        .snapshots()
        .map((s) => s.docs.map((d) => Arco.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Arco>> arcosCompartilhados() {
    return _arcos
        .where('compartilhado', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Arco.fromMap(d.id, d.data())).toList());
  }

  /// Cria um novo Arco + as 5 etapas fixas (a 1ª liberada, as demais bloqueadas)
  /// e cria a solicitação para o docente orientador escolhido.
  /// Equivale a ControllerArco.criarArco().
  Future<void> criarArco({
    required String nome,
    required String idCriador,
    required Docente orientador,
    required List<Discente> discentes,
  }) async {
    final arcoRef = _arcos.doc();

    final discentesIds = discentes.map((d) => d.id).toSet().toList()..add(idCriador);

    await arcoRef.set({
      'nome': nome,
      'status': 'AGUARDANDO ORIENTADOR',
      'idCriador': idCriador,
      'docenteId': '', // só é preenchido quando o docente aceita a solicitação
      'compartilhado': false,
      'discentesIds': discentesIds..toSet().toList(),
    });

    final batch = _db.batch();
    for (var i = 0; i < nomesEtapas.length; i++) {
      final ordem = i + 1;
      final etapaRef = arcoRef.collection('etapas').doc(ordem.toString());
      batch.set(etapaRef, {
        'ordem': ordem,
        'nome': nomesEtapas[i],
        'resumo': '',
        'status': ordem == 1 ? EtapaStatus.emAndamento : EtapaStatus.bloqueada,
      });
    }
    await batch.commit();

    await _db.collection('solicitacoes').add({
      'arcoId': arcoRef.id,
      'docenteId': orientador.id,
      'nomeArco': nome,
      'status': SolicitacaoStatus.pendente,
    });
  }

  Future<void> excluirArco(String arcoId) async {
    await _arcos.doc(arcoId).delete();
  }

  Future<void> atualizarCompartilhamento(String arcoId, bool compartilhado) async {
    await _arcos.doc(arcoId).update({'compartilhado': compartilhado});
  }

  // ---------------------------------------------------------------------
  // ETAPAS  (equivalente a EtapaDAO + ControllerEtapa)
  // ---------------------------------------------------------------------

  Stream<List<Etapa>> etapasArco(String arcoId) {
    return _arcos
        .doc(arcoId)
        .collection('etapas')
        .orderBy('ordem')
        .snapshots()
        .map((s) => s.docs.map((d) => Etapa.fromMap(d.data(), arcoId)).toList());
  }

  /// Discente envia a etapa para avaliação do docente.
  Future<void> submeterEtapa(String arcoId, int ordem, String resumo) async {
    await _arcos.doc(arcoId).collection('etapas').doc(ordem.toString()).update({
      'resumo': resumo,
      'status': EtapaStatus.enviada,
    });
  }

  /// Discente salva o rascunho sem submeter.
  Future<void> salvarEtapa(String arcoId, int ordem, String resumo) async {
    await _arcos.doc(arcoId).collection('etapas').doc(ordem.toString()).update({
      'resumo': resumo,
    });
  }

  /// Docente aprova a etapa e libera a próxima.
  Future<void> aprovarEtapa(String arcoId, int ordem) async {
    final etapasRef = _arcos.doc(arcoId).collection('etapas');
    final batch = _db.batch();
    batch.update(etapasRef.doc(ordem.toString()), {'status': EtapaStatus.aprovada});

    if (ordem < nomesEtapas.length) {
      batch.update(etapasRef.doc((ordem + 1).toString()), {'status': EtapaStatus.emAndamento});
    } else {
      // última etapa aprovada -> Arco concluído
      batch.update(_arcos.doc(arcoId), {'status': 'CONCLUÍDO'});
    }
    await batch.commit();
  }

  /// Docente reprova/solicita ajuste na etapa.
  Future<void> reprovarEtapa(String arcoId, int ordem) async {
    await _arcos.doc(arcoId).collection('etapas').doc(ordem.toString()).update({
      'status': EtapaStatus.ajustar,
    });
  }

  // ---------------------------------------------------------------------
  // ARQUIVOS  (equivalente a ArquivoDAO + ControllerArquivo)
  // ---------------------------------------------------------------------

  Stream<List<Arquivo>> arquivosEtapa(String arcoId, int ordem) {
    return _arcos
        .doc(arcoId)
        .collection('etapas')
        .doc(ordem.toString())
        .collection('arquivos')
        .snapshots()
        .map((s) => s.docs.map((d) => Arquivo.fromMap(d.id, d.data())).toList());
  }

  Future<void> novoArquivoEtapa({
    required String arcoId,
    required int ordem,
    required String nome,
    required String url,
  }) async {
    await _arcos
        .doc(arcoId)
        .collection('etapas')
        .doc(ordem.toString())
        .collection('arquivos')
        .add({
      'nome': nome,
      'url': url,
      'etapaOrdem': ordem.toString(),
      'arcoId': arcoId,
    });
  }

  Future<void> apagarArquivo({
    required String arcoId,
    required int ordem,
    required String arquivoId,
  }) async {
    await _arcos
        .doc(arcoId)
        .collection('etapas')
        .doc(ordem.toString())
        .collection('arquivos')
        .doc(arquivoId)
        .delete();
  }

  // ---------------------------------------------------------------------
  // MENSAGENS  (equivalente ao chat via Socket.IO)
  // ---------------------------------------------------------------------

  Stream<List<Mensagem>> mensagensArco(String arcoId) {
    return _arcos
        .doc(arcoId)
        .collection('mensagens')
        .orderBy('data')
        .snapshots()
        .map((s) => s.docs.map((d) => Mensagem.fromMap(d.id, d.data())).toList());
  }

  Future<void> enviarMensagem({
    required String arcoId,
    required String texto,
    required String idAutor,
    required String nomeAutor,
    required String emailAutor,
  }) async {
    await _arcos.doc(arcoId).collection('mensagens').add({
      'texto': texto,
      'idAutor': idAutor,
      'nomeAutor': nomeAutor,
      'emailAutor': emailAutor,
      'data': FieldValue.serverTimestamp(),
      'arcoId': arcoId,
    });
  }

  // ---------------------------------------------------------------------
  // SOLICITAÇÕES  (equivalente a SolicitacaoDAO)
  // ---------------------------------------------------------------------

  Stream<List<Solicitacao>> solicitacoesDocente(String docenteId) {
    return _db
        .collection('solicitacoes')
        .where('docenteId', isEqualTo: docenteId)
        .where('status', isEqualTo: SolicitacaoStatus.pendente)
        .snapshots()
        .map((s) => s.docs.map((d) => Solicitacao.fromMap(d.id, d.data())).toList());
  }

  /// Docente aceita a solicitação: vincula-se ao Arco e atualiza o status.
  Future<void> aceitarSolicitacao(Solicitacao solicitacao) async {
    final batch = _db.batch();
    batch.update(_db.collection('solicitacoes').doc(solicitacao.id), {
      'status': SolicitacaoStatus.aceita,
    });
    batch.update(_arcos.doc(solicitacao.arcoId), {
      'docenteId': solicitacao.docenteId,
      'status': 'EM ANDAMENTO',
    });
    await batch.commit();
  }

  // ---------------------------------------------------------------------
  // LISTAS DE USUÁRIOS  (equivalente a buscarTodosDiscentes/buscarTodosDocentes)
  // ---------------------------------------------------------------------

  Stream<List<Discente>> listarDiscentes() {
    return _db
        .collection('discentes')
        .snapshots()
        .map((s) => s.docs.map((d) => Discente.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Docente>> listarDocentes() {
    return _db
        .collection('docentes')
        .snapshots()
        .map((s) => s.docs.map((d) => Docente.fromMap(d.id, d.data())).toList());
  }
}
