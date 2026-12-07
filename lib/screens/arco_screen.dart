import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/arco.dart';
import '../models/etapa.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import 'etapa_screen.dart';
import 'msg_screen.dart';

class ArcoScreen extends StatefulWidget {
  final Arco arco;
  final bool acessoRestrito;

  const ArcoScreen({super.key, required this.arco, required this.acessoRestrito});

  @override
  State<ArcoScreen> createState() => _ArcoScreenState();
}

class _ArcoScreenState extends State<ArcoScreen> {
  final _firestore = FirestoreService();
  late bool _compartilhado = widget.arco.compartilhado;

  Future<void> _excluir() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Arco'),
        content: const Text('Tem certeza que deseja excluir este Arco?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Não')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sim')),
        ],
      ),
    );
    if (confirmar == true) {
      await _firestore.excluirArco(widget.arco.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final podeEditar = widget.arco.verificarPermissao(session.uid ?? '', widget.acessoRestrito);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.arco.nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => MsgScreen(arcoId: widget.arco.id)),
            ),
          ),
          if (podeEditar)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _excluir,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('STATUS: ${widget.arco.status}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            if (podeEditar)
              SwitchListTile(
                value: _compartilhado,
                title: Text(_compartilhado ? 'Compartilhado' : 'Não Compartilhado'),
                onChanged: (v) async {
                  setState(() => _compartilhado = v);
                  await _firestore.atualizarCompartilhamento(widget.arco.id, v);
                },
              ),
            const SizedBox(height: 16),
            const Text('Etapas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            StreamBuilder<List<Etapa>>(
              stream: _firestore.etapasArco(widget.arco.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final etapas = snapshot.data!;
                return Column(
                  children: etapas
                      .map(
                        (etapa) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            enabled: etapa.status != EtapaStatus.bloqueada,
                            leading: _iconeStatus(etapa.status),
                            title: Text(etapa.nome),
                            subtitle: Text(_descricaoStatus(etapa.status)),
                            onTap: etapa.status == EtapaStatus.bloqueada
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => EtapaScreen(
                                          arco: widget.arco,
                                          etapa: etapa,
                                          acessoRestrito: widget.acessoRestrito,
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Icon _iconeStatus(String status) {
    switch (status) {
      case EtapaStatus.bloqueada:
        return const Icon(Icons.lock_outline, color: Colors.grey);
      case EtapaStatus.enviada:
        return const Icon(Icons.hourglass_top, color: Colors.orange);
      case EtapaStatus.aprovada:
        return const Icon(Icons.check_circle_outline, color: Colors.green);
      case EtapaStatus.ajustar:
        return const Icon(Icons.edit_note, color: Colors.red);
      default:
        return const Icon(Icons.play_circle_outline, color: Colors.blue);
    }
  }

  String _descricaoStatus(String status) {
    switch (status) {
      case EtapaStatus.bloqueada:
        return 'Bloqueada';
      case EtapaStatus.emAndamento:
        return 'Em andamento';
      case EtapaStatus.enviada:
        return 'Aguardando avaliação do docente';
      case EtapaStatus.aprovada:
        return 'Aprovada';
      case EtapaStatus.ajustar:
        return 'Necessita ajustes';
      default:
        return status;
    }
  }
}
