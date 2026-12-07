import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/arco.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../widgets/arco_list_item.dart';
import 'arco_screen.dart';

enum ArcoListaModo { meusArcos, compartilhados }

class ArcoListaScreen extends StatelessWidget {
  final ArcoListaModo modo;

  const ArcoListaScreen({super.key, required this.modo});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final firestore = FirestoreService();

    final Stream<List<Arco>> stream;
    final bool acessoRestrito;

    if (modo == ArcoListaModo.compartilhados) {
      stream = firestore.arcosCompartilhados();
      acessoRestrito = true;
    } else {
      stream = session.isDocente
          ? firestore.meusArcosDocente(session.uid!)
          : firestore.meusArcosDiscente(session.uid!);
      acessoRestrito = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(modo == ArcoListaModo.compartilhados ? 'Arcos Compartilhados' : 'Meus Arcos'),
      ),
      body: StreamBuilder<List<Arco>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final arcos = snapshot.data ?? [];
          if (arcos.isEmpty) {
            return const Center(child: Text('Nenhum Arco encontrado.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: arcos.length,
            itemBuilder: (context, i) {
              final arco = arcos[i];
              return ArcoListItem(
                arco: arco,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ArcoScreen(arco: arco, acessoRestrito: acessoRestrito),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
