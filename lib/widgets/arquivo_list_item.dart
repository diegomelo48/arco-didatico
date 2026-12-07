import 'package:flutter/material.dart';

import '../models/arquivo.dart';

class ArquivoListItem extends StatelessWidget {
  final Arquivo arquivo;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const ArquivoListItem({
    super.key,
    required this.arquivo,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
      title: Text(arquivo.nome),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
