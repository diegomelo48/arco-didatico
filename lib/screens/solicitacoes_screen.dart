import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/solicitacao.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../widgets/solicitacao_list_item.dart';

class SolicitacoesScreen extends StatelessWidget {
  const SolicitacoesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Solicitações')),
      body: StreamBuilder<List<Solicitacao>>(
        stream: firestore.solicitacoesDocente(session.uid ?? ''),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final solicitacoes = snapshot.data!;
          if (solicitacoes.isEmpty) {
            return const Center(child: Text('Nenhuma solicitação pendente.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: solicitacoes.length,
            itemBuilder: (context, i) {
              final s = solicitacoes[i];
              return SolicitacaoListItem(
                solicitacao: s,
                onAceitar: () async {
                  await firestore.aceitarSolicitacao(s);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Você agora orienta "${s.nomeArco}"!')),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
