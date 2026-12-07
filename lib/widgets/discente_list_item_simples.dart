import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/discente.dart';

class DiscenteListItemSimples extends StatelessWidget {
  final Discente discente;
  final VoidCallback? onRemover;

  const DiscenteListItemSimples({super.key, required this.discente, this.onRemover});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: discente.foto.isNotEmpty ? CachedNetworkImageProvider(discente.foto) : null,
        child: discente.foto.isEmpty ? const Icon(Icons.person) : null,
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
