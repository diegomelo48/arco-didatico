import 'package:flutter/material.dart';

import '../utils/foto_utils.dart';
import '../models/docente.dart';

class DocenteListItem extends StatelessWidget {
  final Docente docente;
  final VoidCallback? onTap;

  const DocenteListItem({super.key, required this.docente, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: fotoProvider(docente.foto),
      ),
      title: Text(docente.nome),
      subtitle: Text('${docente.formacao}\n${docente.email}'),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}
