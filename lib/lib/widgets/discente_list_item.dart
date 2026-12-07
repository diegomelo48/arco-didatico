import 'package:flutter/material.dart';

import '../utils/foto_utils.dart';
import '../models/discente.dart';

class DiscenteListItem extends StatelessWidget {
  final Discente discente;
  final ValueChanged<bool> onChanged;

  const DiscenteListItem({super.key, required this.discente, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: discente.checked,
      onChanged: (v) => onChanged(v ?? false),
      secondary: CircleAvatar(
        backgroundImage: fotoProvider(discente.foto),
      ),
      title: Text(discente.nome),
      subtitle: Text('${discente.instituicao}\n${discente.email}'),
      isThreeLine: true,
    );
  }
}
