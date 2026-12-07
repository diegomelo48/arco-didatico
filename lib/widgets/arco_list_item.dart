import 'package:flutter/material.dart';

import '../models/arco.dart';

class ArcoListItem extends StatelessWidget {
  final Arco arco;
  final VoidCallback onTap;

  const ArcoListItem({super.key, required this.arco, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.folder_special),
        title: Text('NOME: ${arco.nome}'),
        subtitle: Text('STATUS: ${arco.status}'),
        trailing: arco.compartilhado ? const Icon(Icons.share, size: 18) : null,
        onTap: onTap,
      ),
    );
  }
}
