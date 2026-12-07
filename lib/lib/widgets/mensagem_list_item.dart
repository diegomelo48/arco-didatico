import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

import '../models/mensagem.dart';

class MensagemListItem extends StatelessWidget {
  final Mensagem mensagem;
  final bool minha;

  const MensagemListItem({super.key, required this.mensagem, required this.minha});

  @override
  Widget build(BuildContext context) {
    final hora = DateFormat('dd/MM HH:mm').format(mensagem.data);
    return Align(
      alignment: minha ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: minha
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!minha)
              Text(
                mensagem.nomeAutor,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            Text(mensagem.texto),
            const SizedBox(height: 4),
            Text(hora, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
