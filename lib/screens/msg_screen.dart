import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mensagem.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../widgets/mensagem_list_item.dart';

class MsgScreen extends StatefulWidget {
  final String arcoId;

  const MsgScreen({super.key, required this.arcoId});

  @override
  State<MsgScreen> createState() => _MsgScreenState();
}

class _MsgScreenState extends State<MsgScreen> {
  final _msgController = TextEditingController();
  final _firestore = FirestoreService();
  final _scrollController = ScrollController();
  bool _enviando = false;

  Future<void> _enviar() async {
    final texto = _msgController.text.trim();
    if (texto.isEmpty) return;

    final session = context.read<Session>();
    setState(() => _enviando = true);
    try {
      await _firestore.enviarMensagem(
        arcoId: widget.arcoId,
        texto: texto,
        idAutor: session.uid ?? '',
        nomeAutor: session.nome ?? '',
        emailAutor: session.email ?? '',
      );
      _msgController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mensagens')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<Mensagem>>(
                stream: _firestore.mensagensArco(widget.arcoId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final mensagens = snapshot.data!;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                    }
                  });
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: mensagens.length,
                    itemBuilder: (context, i) {
                      final m = mensagens[i];
                      return MensagemListItem(mensagem: m, minha: m.idAutor == session.uid);
                    },
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgController,
                        decoration: const InputDecoration(
                          hintText: 'Digite uma mensagem...',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onSubmitted: (_) => _enviar(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _enviando ? null : _enviar,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
