import 'package:flutter/material.dart';

import '../utils/foto_utils.dart';
import '../models/discente.dart';

class DiscenteListItemSimples extends StatelessWidget {
  final Discente discente;
  final VoidCallback? onRemover;

  const DiscenteListItemSimples({super.key, required this.discente, this.onRemover});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: fotoProvider(discente.foto),
      ),
      title: Text(discente.nome),
      subtitle: Text('${discente.instituicao}\n${discente.email}'),
      isThreeLine: true,
      trailing: onRemover != null
          ? IconButton(icon: const Icon(Icons.close), onPressed: onRemover)
          : null,
    );
  }
}
