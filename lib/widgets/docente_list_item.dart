import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/docente.dart';

class DocenteListItem extends StatelessWidget {
  final Docente docente;
  final VoidCallback? onTap;

  const DocenteListItem({super.key, required this.docente, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: docente.foto.isNotEmpty ? CachedNetworkImageProvider(docente.foto) : null,
        child: docente.foto.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(docente.nome),
      subtitle: Text('${docente.formacao}\n${docente.email}'),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}
