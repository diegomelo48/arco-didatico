import 'package:flutter/material.dart';

import '../models/solicitacao.dart';

class SolicitacaoListItem extends StatelessWidget {
  final Solicitacao solicitacao;
  final VoidCallback onAceitar;

  const SolicitacaoListItem({super.key, required this.solicitacao, required this.onAceitar});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.mail_outline),
        title: Text(solicitacao.nomeArco),
        trailing: FilledButton(
          onPressed: onAceitar,
          child: const Text('Aceitar'),
        ),
      ),
    );
  }
}
